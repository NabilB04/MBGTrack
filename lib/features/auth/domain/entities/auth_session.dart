// MBGTrack — AuthSession entity.
//
// Session = AuthUser + claims-derived hints + the AuthMethod that
// established the session. Used by the route guard, the splash redirector,
// and the session controller.

import 'package:equatable/equatable.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_method.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.user,
    required this.method,
    required this.issuedAt,
    required this.tokenExpiresAt,
    this.deviceId,
  });

  final AuthUser user;
  final AuthMethod method;
  final DateTime issuedAt;

  /// Best-known expiry of the underlying ID token. Used by the session
  /// controller to schedule a silent refresh and by the guard to decide
  /// when to bounce to login.
  final DateTime tokenExpiresAt;

  /// Local device identifier (architecture §8.1 device binding).
  final String? deviceId;

  UserRole get role => user.role;
  String get orgPath => user.orgPath;

  bool isExpiredAt(DateTime now) => !now.isBefore(tokenExpiresAt);

  @override
  List<Object?> get props => <Object?>[
        user,
        method,
        issuedAt,
        tokenExpiresAt,
        deviceId,
      ];
}

/// Output of `verifyOtp` when the platform requires a second step.
/// On Android, OTP can be auto-resolved by Play Services; on iOS / web a
/// manual code entry is mandatory.
class OtpChallenge extends Equatable {
  const OtpChallenge({
    required this.verificationId,
    required this.phoneE164,
    required this.resendToken,
    required this.expiresAt,
  });

  final String verificationId;
  final String phoneE164;
  final int? resendToken;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  @override
  List<Object?> get props =>
      <Object?>[verificationId, phoneE164, resendToken, expiresAt];
}
