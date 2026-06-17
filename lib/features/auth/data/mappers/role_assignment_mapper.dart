// MBGTrack — RoleAssignment mapper.

import 'package:mbgtrack/features/auth/data/dtos/role_assignment_dto.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

abstract final class RoleAssignmentMapper {
  /// Translates a wire DTO into a domain entity. Returns `null` when the
  /// wire role is unknown so callers can drop unsupported assignments
  /// instead of crashing on a forward-compat schema.
  static RoleAssignment? toEntity(RoleAssignmentDto dto) {
    final role = UserRole.fromWire(dto.roleWire);
    if (role == null) return null;
    return RoleAssignment(
      id: dto.id,
      userId: dto.userId,
      role: role,
      orgUnitId: dto.orgUnitId,
      orgPath: dto.orgPath,
      validFrom: DateTime.fromMillisecondsSinceEpoch(dto.validFromMillis),
      validTo: dto.validToMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(dto.validToMillis!),
      grantedBy: dto.grantedBy,
    );
  }
}
