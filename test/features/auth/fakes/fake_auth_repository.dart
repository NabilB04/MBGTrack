// MBGTrack — Fake AuthRepository for Phase 2 unit tests.
//
// Hand-rolled (not generated) so tests stay independent of `mocktail` /
// `firebase_auth_mocks`. Each method honors the canned result set on the
// fields below; flip them in `setUp` to drive a given controller path.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/auth_failures.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  Either<Failure, AuthSession> signInResult = const Left(
    UnknownFailure(message: 'no canned result'),
  );
  Either<Failure, OtpChallenge> otpResult = const Left(
    UnknownFailure(message: 'no canned result'),
  );
  Either<Failure, AuthSession> confirmResult = const Left(
    UnknownFailure(message: 'no canned result'),
  );
  Either<Failure, void> signOutResult = const Right<Failure, void>(null);
  Either<Failure, AuthSession> refreshResult = const Left(
    UnknownFailure(message: 'no canned result'),
  );

  AuthSession? cachedSession;

  int signInWithEmailCalls = 0;
  int requestOtpCalls = 0;
  int confirmOtpCalls = 0;
  int signOutCalls = 0;
  int refreshClaimsCalls = 0;

  final List<AuthSession?> _emissions = <AuthSession?>[];

  void emit(AuthSession? session) {
    cachedSession = session;
    _emissions.add(session);
  }

  @override
  Stream<AuthSession?> watchSession() async* {
    if (cachedSession != null) yield cachedSession;
    for (final e in _emissions) {
      yield e;
    }
  }

  @override
  AuthSession? currentSession() => cachedSession;

  @override
  Future<Either<Failure, AuthSession>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signInWithEmailCalls++;
    return signInResult;
  }

  @override
  Future<Either<Failure, OtpChallenge>> requestOtp({
    required String phoneE164,
    int? resendToken,
  }) async {
    requestOtpCalls++;
    return otpResult;
  }

  @override
  Future<Either<Failure, AuthSession>> confirmOtp({
    required OtpChallenge challenge,
    required String smsCode,
  }) async {
    confirmOtpCalls++;
    return confirmResult;
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    signOutCalls++;
    return signOutResult;
  }

  @override
  Future<Either<Failure, AuthSession>> refreshClaims() async {
    refreshClaimsCalls++;
    return refreshResult;
  }

  @override
  Future<Either<Failure, AuthUser>> loadProfile(String userId) async {
    final s = cachedSession;
    if (s != null && s.user.id == userId) return Right(s.user);
    return const Left(
      UserProfileMissingFailure(message: 'no profile in fake'),
    );
  }

  @override
  Future<Either<Failure, AuthSession>> switchActiveRole(
    RoleAssignment next,
  ) async {
    final s = cachedSession;
    if (s == null) {
      return const Left(AuthFailure(message: 'no active session'));
    }
    return Right(AuthSession(
      user: s.user.switchAssignment(next),
      method: s.method,
      issuedAt: s.issuedAt,
      tokenExpiresAt: s.tokenExpiresAt,
      deviceId: s.deviceId,
    ));
  }
}

// We need this here so the test file's import resolves UserProfileMissing-
// Failure / AuthFailure without re-importing core/error.
// Re-exporting is unnecessary because tests already import core/error.
