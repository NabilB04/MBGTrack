// MBGTrack — UserProfile mapper.
//
// Translates UserProfileDto + RoleAssignment list into the domain
// AuthUser entity. Keeps Firestore knowledge out of the domain layer.

import 'package:mbgtrack/features/auth/data/dtos/user_profile_dto.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';

abstract final class UserProfileMapper {
  static AuthUser toEntity({
    required UserProfileDto dto,
    required List<RoleAssignment> assignments,
    required RoleAssignment activeAssignment,
  }) {
    return AuthUser(
      id: dto.id,
      displayName: dto.displayName,
      email: dto.email,
      phone: dto.phone,
      status: _statusFromWire(dto.statusWire),
      assignments: assignments,
      activeAssignment: activeAssignment,
      locale: dto.locale,
      lastActiveAt: dto.lastActiveAtMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(dto.lastActiveAtMillis!),
    );
  }

  static UserStatus _statusFromWire(String wire) {
    switch (wire) {
      case 'active':
        return UserStatus.active;
      case 'pending_verification':
      case 'pending':
        return UserStatus.pendingVerification;
      case 'suspended':
        return UserStatus.suspended;
      case 'disabled':
        return UserStatus.disabled;
      default:
        return UserStatus.disabled;
    }
  }
}
