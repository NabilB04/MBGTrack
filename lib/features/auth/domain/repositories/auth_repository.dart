// MBGTrack — AuthRepository contract.
//
// Domain-layer interface. Pure Dart: depends only on Either, the auth
// entities, and the failure taxonomy. Concrete implementation lives in
// lib/features/auth/data/repositories/auth_repository_impl.dart and is
// injected through Riverpod (see authRepositoryProvider).
//
// Method shapes follow the Clean Architecture rule: every fallible boundary
// returns Either<Failure, T>; never throws to the controller layer.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';

abstract interface class AuthRepository {
  /// Hot stream of the current session. Emits `null` when signed out.
  /// The session controller listens; the route guard subscribes through
  /// Riverpod so the router refreshes on every transition.
  Stream<AuthSession?> watchSession();

  /// Returns the cached session synchronously, if any. Used by the splash
  /// page to skip the loading state on warm starts.
  AuthSession? currentSession();

  /// Email + password sign-in (admin / nutritionist / auditor / vendor).
  Future<Either<Failure, AuthSession>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Initiates a phone OTP request. Returns a challenge the caller passes
  /// back into [confirmOtp]. On Android the SDK can auto-resolve, in which
  /// case the underlying [watchSession] stream may emit before the caller
  /// calls [confirmOtp] — controllers must tolerate either path.
  Future<Either<Failure, OtpChallenge>> requestOtp({
    required String phoneE164,
    int? resendToken,
  });

  /// Completes a phone OTP challenge and establishes a session.
  Future<Either<Failure, AuthSession>> confirmOtp({
    required OtpChallenge challenge,
    required String smsCode,
  });

  /// Signs the user out everywhere on this device (Firebase Auth + cached
  /// profile + secure storage tokens).
  Future<Either<Failure, void>> signOut();

  /// Forces a custom-claims refresh after a role grant / revoke. The auth
  /// stream re-emits an updated session afterwards.
  Future<Either<Failure, AuthSession>> refreshClaims();

  /// Loads the AuthUser profile + role assignments for [userId]. Pulled
  /// after Firebase Auth resolves the UID; used to build [AuthSession].
  Future<Either<Failure, AuthUser>> loadProfile(String userId);

  /// Switches the active role assignment when a user holds more than one
  /// (e.g., a Regional Admin who is also a Nutritionist for a province).
  Future<Either<Failure, AuthSession>> switchActiveRole(RoleAssignment next);
}
