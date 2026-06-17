// MBGTrack — AuthUser entity.
//
// Domain projection of `users/{userId}` (architecture §7.3) merged with the
// active role assignment. This is what the rest of the app reads via the
// session controller; presentation code should never depend on the
// underlying `firebase_auth` `User` object directly.

import 'package:equatable/equatable.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

enum UserStatus {
  active,
  pendingVerification,
  suspended,
  disabled;

  bool get canSignIn => this == UserStatus.active;
}

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.displayName,
    required this.status,
    required this.assignments,
    required this.activeAssignment,
    this.email,
    this.phone,
    this.locale,
    this.lastActiveAt,
  });

  /// Firebase Auth UID. Same value used as `users/{userId}` doc id.
  final String id;

  final String displayName;
  final String? email;
  final String? phone;
  final UserStatus status;

  /// All non-expired role assignments visible to this user.
  final List<RoleAssignment> assignments;

  /// The assignment currently driving the UI shell + RBAC.
  final RoleAssignment activeAssignment;

  /// BCP-47 locale tag (`id-ID`, `en-US`).
  final String? locale;

  final DateTime? lastActiveAt;

  UserRole get role => activeAssignment.role;
  String get orgPath => activeAssignment.orgPath;
  String get orgUnitId => activeAssignment.orgUnitId;

  AuthUser switchAssignment(RoleAssignment next) {
    if (!assignments.any((RoleAssignment a) => a.id == next.id)) {
      throw ArgumentError(
        'Cannot switch to assignment ${next.id}: not in user assignments.',
      );
    }
    return AuthUser(
      id: id,
      displayName: displayName,
      status: status,
      assignments: assignments,
      activeAssignment: next,
      email: email,
      phone: phone,
      locale: locale,
      lastActiveAt: lastActiveAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        displayName,
        email,
        phone,
        status,
        assignments,
        activeAssignment,
        locale,
        lastActiveAt,
      ];
}
