// MBGTrack — Auth remote datasource (Firebase Auth).
//
// Thin adapter over FirebaseAuth that returns plain Dart types so the
// repository can map them without leaking Firebase types upward.
// Throws AppException on failure; the repository converts to Failure.

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import 'package:mbgtrack/core/error/app_exception.dart';

/// Outcome of a successful credential exchange. The repository combines
/// this with the Firestore profile to assemble an [AuthSession].
class AuthRemoteResult {
  const AuthRemoteResult({
    required this.uid,
    required this.email,
    required this.phone,
    required this.idTokenExpiresAt,
    required this.providerId,
  });

  final String uid;
  final String? email;
  final String? phone;
  final DateTime idTokenExpiresAt;
  final String providerId;
}

/// State of a phone OTP flow as returned by [AuthRemoteDataSource.requestOtp].
class OtpRequestResult {
  const OtpRequestResult({
    required this.verificationId,
    required this.resendToken,
    required this.expiresAt,
    required this.autoResolved,
    this.autoResolvedResult,
  });

  final String verificationId;
  final int? resendToken;
  final DateTime expiresAt;

  /// On Android the SDK can complete verification automatically. When this
  /// is `true`, [autoResolvedResult] is non-null and the caller does not
  /// need to call [AuthRemoteDataSource.confirmOtp].
  final bool autoResolved;
  final AuthRemoteResult? autoResolvedResult;
}

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._auth);

  final fb_auth.FirebaseAuth _auth;

  /// Hot stream of UIDs. Repository turns this into AuthSession by combining
  /// with the Firestore profile lookup.
  Stream<String?> uidChanges() => _auth.idTokenChanges().map((u) => u?.uid);

  String? currentUid() => _auth.currentUser?.uid;

  Future<DateTime> _expiryFromCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      // Default to 1h forward when we cannot probe; repository will refresh.
      return DateTime.now().add(const Duration(hours: 1));
    }
    final token = await user.getIdTokenResult();
    return token.expirationTime ?? DateTime.now().add(const Duration(hours: 1));
  }

  Future<AuthRemoteResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const AppException(
          kind: AppExceptionKind.auth,
          code: 'no-user',
          message: 'Sign-in succeeded but no user object was returned.',
        );
      }
      return AuthRemoteResult(
        uid: user.uid,
        email: user.email,
        phone: user.phoneNumber,
        idTokenExpiresAt: await _expiryFromCurrentUser(),
        providerId: 'password',
      );
    } on fb_auth.FirebaseAuthException catch (e, st) {
      throw _mapFirebase(e, st);
    } catch (e, st) {
      throw AppException(
        kind: AppExceptionKind.unknown,
        message: e.toString(),
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<OtpRequestResult> requestOtp({
    required String phoneE164,
    int? resendToken,
  }) async {
    final completer = Completer<OtpRequestResult>();
    DateTime? sentAt;
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneE164,
        forceResendingToken: resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (fb_auth.PhoneAuthCredential cred) async {
          // Android instant verification path. We sign in here so the auth
          // stream emits, but we still need to fulfil the future for the
          // controller — the controller tolerates either path.
          if (completer.isCompleted) return;
          try {
            final userCred = await _auth.signInWithCredential(cred);
            final user = userCred.user;
            if (user == null) {
              completer.completeError(
                const AppException(
                  kind: AppExceptionKind.auth,
                  code: 'no-user',
                  message: 'Auto-resolution returned no user.',
                ),
              );
              return;
            }
            completer.complete(
              OtpRequestResult(
                verificationId: '', // not needed on auto-resolve path
                resendToken: null,
                expiresAt: DateTime.now().add(const Duration(minutes: 5)),
                autoResolved: true,
                autoResolvedResult: AuthRemoteResult(
                  uid: user.uid,
                  email: user.email,
                  phone: user.phoneNumber,
                  idTokenExpiresAt: await _expiryFromCurrentUser(),
                  providerId: 'phone',
                ),
              ),
            );
          } on fb_auth.FirebaseAuthException catch (e, st) {
            if (!completer.isCompleted) {
              completer.completeError(_mapFirebase(e, st));
            }
          }
        },
        verificationFailed: (fb_auth.FirebaseAuthException e) {
          if (!completer.isCompleted) {
            completer.completeError(_mapFirebase(e, StackTrace.current));
          }
        },
        codeSent: (String verificationId, int? token) {
          sentAt = DateTime.now();
          if (completer.isCompleted) return;
          completer.complete(
            OtpRequestResult(
              verificationId: verificationId,
              resendToken: token,
              expiresAt: sentAt!.add(const Duration(minutes: 5)),
              autoResolved: false,
            ),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // SDK has stopped listening for auto-resolution. If we have not
          // resolved by now we leave the future to time out organically.
        },
      );
    } on fb_auth.FirebaseAuthException catch (e, st) {
      if (!completer.isCompleted) completer.completeError(_mapFirebase(e, st));
    } catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(
          AppException(
            kind: AppExceptionKind.unknown,
            message: e.toString(),
            cause: e,
            stackTrace: st,
          ),
        );
      }
    }
    return completer.future;
  }

  Future<AuthRemoteResult> confirmOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final cred = fb_auth.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final userCred = await _auth.signInWithCredential(cred);
      final user = userCred.user;
      if (user == null) {
        throw const AppException(
          kind: AppExceptionKind.auth,
          code: 'no-user',
          message: 'OTP exchange returned no user.',
        );
      }
      return AuthRemoteResult(
        uid: user.uid,
        email: user.email,
        phone: user.phoneNumber,
        idTokenExpiresAt: await _expiryFromCurrentUser(),
        providerId: 'phone',
      );
    } on fb_auth.FirebaseAuthException catch (e, st) {
      throw _mapFirebase(e, st);
    } catch (e, st) {
      throw AppException(
        kind: AppExceptionKind.unknown,
        message: e.toString(),
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// Returns the canonical custom claims for the current user. The
  /// repository inspects these to verify the role/orgPath that the backend
  /// has stamped on the Firebase Auth token (architecture §8.2).
  Future<Map<String, Object?>> readClaims({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return const <String, Object?>{};
    final token = await user.getIdTokenResult(forceRefresh);
    return token.claims ?? const <String, Object?>{};
  }

  Future<DateTime> tokenExpiry({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) {
      return DateTime.now().add(const Duration(hours: 1));
    }
    final token = await user.getIdTokenResult(forceRefresh);
    return token.expirationTime ?? DateTime.now().add(const Duration(hours: 1));
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e, st) {
      throw AppException(
        kind: AppExceptionKind.unknown,
        message: 'Sign out failed: $e',
        cause: e,
        stackTrace: st,
      );
    }
  }

  AppException _mapFirebase(
    fb_auth.FirebaseAuthException e,
    StackTrace stackTrace,
  ) {
    final kind = switch (e.code) {
      'invalid-verification-code' ||
      'invalid-verification-id' ||
      'session-expired' =>
        AppExceptionKind.validation,
      'too-many-requests' || 'quota-exceeded' => AppExceptionKind.permission,
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' ||
      'invalid-email' =>
        AppExceptionKind.auth,
      'user-disabled' => AppExceptionKind.permission,
      'network-request-failed' => AppExceptionKind.network,
      'app-check-token-invalid' || 'app-not-authorized' =>
        AppExceptionKind.auth,
      _ => AppExceptionKind.auth,
    };
    return AppException(
      kind: kind,
      code: e.code,
      message: e.message,
      cause: e,
      stackTrace: stackTrace,
    );
  }
}
