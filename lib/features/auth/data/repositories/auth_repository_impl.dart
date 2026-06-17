// MBGTrack — AuthRepository implementation.
//
// Orchestrates the three datasources:
//   - AuthRemoteDataSource (Firebase Auth)
//   - UserProfileRemoteDataSource (Firestore /users + /roleAssignments)
//   - AuthLocalDataSource (secure-storage cache for fast warm starts)
//
// Responsibilities:
//   - Translate AppException -> Failure (Either<Failure, T>) — domain never
//     sees Firebase types.
//   - Maintain a hot session stream by combining uidChanges() with profile
//     reads + the cached snapshot.
//   - Pick the active role assignment per architecture §6.1: preferred id
//     from cache or `users.defaultRoleId`, else the first non-expired role,
//     else NoActiveRoleFailure.
//
// Conflict resolution: the server is authoritative on claims; if claims
// disagree with the chosen assignment we re-emit using the claim's role.

import 'dart:async';

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/app_exception.dart';
import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/core/logging/app_logger.dart';
import 'package:mbgtrack/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:mbgtrack/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mbgtrack/features/auth/data/datasources/user_profile_remote_datasource.dart';
import 'package:mbgtrack/features/auth/data/mappers/role_assignment_mapper.dart';
import 'package:mbgtrack/features/auth/data/mappers/user_profile_mapper.dart';
import 'package:mbgtrack/features/auth/domain/auth_failures.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_method.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required UserProfileRemoteDataSource profile,
    required AuthLocalDataSource cache,
  })  : _remote = remote,
        _profile = profile,
        _cache = cache {
    _bindUidChanges();
  }

  final AuthRemoteDataSource _remote;
  final UserProfileRemoteDataSource _profile;
  final AuthLocalDataSource _cache;

  final StreamController<AuthSession?> _controller =
      StreamController<AuthSession?>.broadcast();
  AuthSession? _current;
  StreamSubscription<String?>? _uidSub;

  // Used by confirmOtp / signInWithEmail to attribute the next session
  // emission to the correct AuthMethod. Reset to phoneOtp by default.
  AuthMethod _lastAttemptedMethod = AuthMethod.phoneOtp;

  void _bindUidChanges() {
    _uidSub = _remote.uidChanges().listen((uid) async {
      if (uid == null) {
        _current = null;
        await _cache.clear();
        _controller.add(null);
        return;
      }
      try {
        final session = await _hydrateSession(uid, _lastAttemptedMethod);
        _current = session;
        _controller.add(session);
      } catch (e, st) {
        AppLogger.w(
          'Failed to hydrate session from uid stream',
          error: e,
          stackTrace: st,
        );
        // Keep last good session; controllers can call refreshClaims to retry.
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  @override
  Stream<AuthSession?> watchSession() => _controller.stream;

  @override
  AuthSession? currentSession() => _current;

  @override
  Future<Either<Failure, AuthSession>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _lastAttemptedMethod = AuthMethod.emailPassword;
    try {
      final result = await _remote.signInWithEmail(
        email: email,
        password: password,
      );
      final session = await _hydrateSession(result.uid, AuthMethod.emailPassword);
      _current = session;
      _controller.add(session);
      return Right(session);
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } catch (e, st) {
      AppLogger.e('signInWithEmail unknown error',
          error: e, stackTrace: st);
      return Left(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Either<Failure, OtpChallenge>> requestOtp({
    required String phoneE164,
    int? resendToken,
  }) async {
    _lastAttemptedMethod = AuthMethod.phoneOtp;
    try {
      final result = await _remote.requestOtp(
        phoneE164: phoneE164,
        resendToken: resendToken,
      );

      // On Android the verification can auto-resolve. The session stream
      // will emit naturally; we still return a challenge so the OTP page
      // can subscribe and react. We use a sentinel verificationId.
      if (result.autoResolved) {
        return Right(OtpChallenge(
          verificationId: '',
          phoneE164: phoneE164,
          resendToken: result.resendToken,
          expiresAt: result.expiresAt,
        ));
      }

      return Right(OtpChallenge(
        verificationId: result.verificationId,
        phoneE164: phoneE164,
        resendToken: result.resendToken,
        expiresAt: result.expiresAt,
      ));
    } on AppException catch (e) {
      return Left(_toFailure(e, otpContext: true));
    } catch (e, st) {
      AppLogger.e('requestOtp unknown error', error: e, stackTrace: st);
      return Left(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Either<Failure, AuthSession>> confirmOtp({
    required OtpChallenge challenge,
    required String smsCode,
  }) async {
    _lastAttemptedMethod = AuthMethod.phoneOtp;
    try {
      // If the challenge is the auto-resolved sentinel, the session stream
      // already produced the new session — wait for it.
      if (challenge.verificationId.isEmpty) {
        final hydrated = await _waitForNextNonNullSession();
        if (hydrated == null) {
          return const Left(OtpFailure(
            code: 'auto_resolution_lost',
            message: 'Auto-resolved session disappeared before completion.',
          ));
        }
        return Right(hydrated);
      }

      final result = await _remote.confirmOtp(
        verificationId: challenge.verificationId,
        smsCode: smsCode,
      );
      final session = await _hydrateSession(result.uid, AuthMethod.phoneOtp);
      _current = session;
      _controller.add(session);
      return Right(session);
    } on AppException catch (e) {
      return Left(_toFailure(e, otpContext: true));
    } catch (e, st) {
      AppLogger.e('confirmOtp unknown error', error: e, stackTrace: st);
      return Left(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _remote.signOut();
      await _cache.clear();
      _current = null;
      _controller.add(null);
      return const Right(null);
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } catch (e, st) {
      AppLogger.e('signOut unknown error', error: e, stackTrace: st);
      return Left(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Either<Failure, AuthSession>> refreshClaims() async {
    try {
      final uid = _remote.currentUid();
      if (uid == null) {
        return const Left(AuthFailure(
          code: 'no_session',
          message: 'No active session to refresh.',
        ));
      }
      // Force-refresh the ID token so custom claims are repulled.
      await _remote.readClaims(forceRefresh: true);
      final session = await _hydrateSession(uid, _current?.method ?? _lastAttemptedMethod);
      _current = session;
      _controller.add(session);
      return Right(session);
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } catch (e, st) {
      AppLogger.e('refreshClaims unknown error', error: e, stackTrace: st);
      return Left(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> loadProfile(String userId) async {
    try {
      final dto = await _profile.readProfile(userId);
      if (dto == null) {
        return const Left(UserProfileMissingFailure(
          code: 'profile_missing',
          message:
              'User profile not yet provisioned. The post-signup function may '
              'still be running.',
        ));
      }
      final assignments = await _readActiveAssignments(userId);
      if (assignments.isEmpty) {
        return const Left(NoActiveRoleFailure(
          code: 'no_active_role',
          message:
              'No active role assignment. Ask your SPPG manager / regional '
              'admin to grant one.',
        ));
      }
      final active = _selectActive(assignments, preferred: dto.defaultRoleAssignmentId);
      return Right(UserProfileMapper.toEntity(
        dto: dto,
        assignments: assignments,
        activeAssignment: active,
      ));
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } catch (e, st) {
      AppLogger.e('loadProfile unknown error', error: e, stackTrace: st);
      return Left(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Either<Failure, AuthSession>> switchActiveRole(
    RoleAssignment next,
  ) async {
    final current = _current;
    if (current == null) {
      return const Left(AuthFailure(
        code: 'no_session',
        message: 'No active session to switch role on.',
      ));
    }
    try {
      final updatedUser = current.user.switchAssignment(next);
      final session = AuthSession(
        user: updatedUser,
        method: current.method,
        issuedAt: current.issuedAt,
        tokenExpiresAt: current.tokenExpiresAt,
        deviceId: current.deviceId,
      );
      await _cache.write(_snapshot(session));
      _current = session;
      _controller.add(session);
      return Right(session);
    } on ArgumentError catch (e) {
      return Left(ValidationFailure(message: e.message?.toString(), cause: e));
    }
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  Future<AuthSession> _hydrateSession(String uid, AuthMethod method) async {
    final dto = await _profile.readProfile(uid);
    if (dto == null) {
      throw const AppException(
        kind: AppExceptionKind.server,
        code: 'profile_missing',
        message: 'User profile not provisioned yet.',
      );
    }
    final assignments = await _readActiveAssignments(uid);
    if (assignments.isEmpty) {
      throw const AppException(
        kind: AppExceptionKind.permission,
        code: 'no_active_role',
        message: 'No active role assignment.',
      );
    }

    final cached = await _cache.read();
    final preferredId = cached?.userId == uid
        ? cached?.activeAssignmentId
        : dto.defaultRoleAssignmentId;
    var active = _selectActive(assignments, preferred: preferredId);

    // If the backend has stamped a different role on the auth claims
    // (architecture §8.2), realign so RBAC and UI agree.
    final claims = await _remote.readClaims();
    final claimRoleWire = claims['role'] as String?;
    final claimAssignmentId = claims['assignmentId'] as String?;
    if (claimAssignmentId != null) {
      final match = assignments
          .where((RoleAssignment a) => a.id == claimAssignmentId)
          .toList();
      if (match.isNotEmpty) active = match.first;
    } else if (claimRoleWire != null) {
      final claimRole = UserRole.fromWire(claimRoleWire);
      if (claimRole != null && active.role != claimRole) {
        final match = assignments
            .where((RoleAssignment a) => a.role == claimRole)
            .toList();
        if (match.isNotEmpty) active = match.first;
      }
    }

    final user = UserProfileMapper.toEntity(
      dto: dto,
      assignments: assignments,
      activeAssignment: active,
    );

    final session = AuthSession(
      user: user,
      method: method,
      issuedAt: DateTime.now(),
      tokenExpiresAt: await _remote.tokenExpiry(),
      deviceId: cached?.deviceId,
    );
    await _cache.write(_snapshot(session));
    return session;
  }

  Future<List<RoleAssignment>> _readActiveAssignments(String uid) async {
    final dtos = await _profile.readAssignments(uid);
    final now = DateTime.now();
    final out = <RoleAssignment>[];
    for (final dto in dtos) {
      final entity = RoleAssignmentMapper.toEntity(dto);
      if (entity == null) continue;
      if (entity.isActiveAt(now)) out.add(entity);
    }
    return out;
  }

  RoleAssignment _selectActive(
    List<RoleAssignment> assignments, {
    String? preferred,
  }) {
    if (preferred != null && preferred.isNotEmpty) {
      for (final a in assignments) {
        if (a.id == preferred) return a;
      }
    }
    // Default: prefer the highest-privilege role (super > regional > sppg ...)
    assignments.sort(
      (a, b) => _rolePriority(a.role).compareTo(_rolePriority(b.role)),
    );
    return assignments.first;
  }

  int _rolePriority(UserRole role) => switch (role) {
        UserRole.superAdmin => 0,
        UserRole.regionalAdmin => 1,
        UserRole.auditor => 2,
        UserRole.sppgManager => 3,
        UserRole.nutritionist => 4,
        UserRole.logistics => 5,
        UserRole.kitchenStaff => 6,
        UserRole.schoolCoordinator => 7,
        UserRole.vendor => 8,
        UserRole.parent => 9,
      };

  AuthCacheSnapshot _snapshot(AuthSession session) => AuthCacheSnapshot(
        userId: session.user.id,
        activeAssignmentId: session.user.activeAssignment.id,
        activeRoleWire: session.user.role.wire,
        activeOrgPath: session.user.orgPath,
        cachedAtMillis: DateTime.now().millisecondsSinceEpoch,
        deviceId: session.deviceId,
      );

  /// Awaits the next session emission. Used by the OTP auto-resolve path
  /// where the verification completes before [confirmOtp] is invoked.
  Future<AuthSession?> _waitForNextNonNullSession({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (_current != null) return _current;
    return _controller.stream
        .firstWhere((s) => s != null, orElse: () => null)
        .timeout(timeout, onTimeout: () => null);
  }

  Failure _toFailure(AppException e, {bool otpContext = false}) {
    return switch (e.kind) {
      AppExceptionKind.network =>
        NetworkFailure(message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.timeout =>
        NetworkFailure(message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.server =>
        ServerFailure(message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.permission =>
        e.code == 'too-many-requests' || e.code == 'quota-exceeded'
            ? RateLimitFailure(
                message: e.message, code: e.code, cause: e.cause)
            : PermissionFailure(
                message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.validation => otpContext
          ? OtpFailure(message: e.message, code: e.code, cause: e.cause)
          : ValidationFailure(
              message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.auth => otpContext
          ? OtpFailure(message: e.message, code: e.code, cause: e.cause)
          : (e.code == 'app-check-token-invalid' ||
                  e.code == 'app-not-authorized')
              ? AppCheckFailure(
                  message: e.message, code: e.code, cause: e.cause)
              : (e.code == 'user-disabled')
                  ? AccountInactiveFailure(
                      message: e.message, code: e.code, cause: e.cause)
                  : CredentialFailure(
                      message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.cache =>
        CacheFailure(message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.sync =>
        SyncFailure(message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.cancelled =>
        UnknownFailure(message: e.message, code: e.code, cause: e.cause),
      AppExceptionKind.unknown =>
        UnknownFailure(message: e.message, code: e.code, cause: e.cause),
    };
  }

  Future<void> dispose() async {
    await _uidSub?.cancel();
    await _controller.close();
  }
}
