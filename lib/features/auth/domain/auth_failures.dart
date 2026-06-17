// MBGTrack — Auth feature failures.
//
// Specialization of core/error/failure.dart for the auth bounded context.
// Repositories return Either<AuthRelatedFailure, T>; controllers map them
// to user-facing copy. Mirrors the threat-model entries in architecture
// §8.5 (account takeover, App Check rejection, etc.).

import 'package:mbgtrack/core/error/failure.dart';

/// OTP delivery / verification problems (expired, wrong code, too many tries).
class OtpFailure extends Failure {
  const OtpFailure({super.message, super.code, super.cause});
}

/// Email/password mismatch, disabled account, banned device.
class CredentialFailure extends Failure {
  const CredentialFailure({super.message, super.code, super.cause});
}

/// User authenticated but has no active role assignment yet (architecture
/// §6.1: role granted out-of-band by SPPG manager / regional admin).
class NoActiveRoleFailure extends Failure {
  const NoActiveRoleFailure({super.message, super.code, super.cause});
}

/// User profile doc missing in Firestore even though Firebase Auth knows
/// the UID. Typically means the post-signup Cloud Function hasn't run yet.
class UserProfileMissingFailure extends Failure {
  const UserProfileMissingFailure({super.message, super.code, super.cause});
}

/// Rate limited by the platform (Firebase quota or backend rule).
class RateLimitFailure extends Failure {
  const RateLimitFailure({super.message, super.code, super.cause});
}

/// App Check token missing or rejected (architecture §8.1).
class AppCheckFailure extends Failure {
  const AppCheckFailure({super.message, super.code, super.cause});
}

/// User is signed in but their account status forbids sign-in
/// (suspended, disabled, pending verification — architecture §6.1).
class AccountInactiveFailure extends Failure {
  const AccountInactiveFailure({super.message, super.code, super.cause});
}
