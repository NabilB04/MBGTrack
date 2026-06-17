// MBGTrack — RoleAssignment entity.
//
// Mirrors `roleAssignments/{id}` (architecture §7.2 / §7.3). A user may hold
// multiple assignments; the active one drives navigation + claims. Keeping
// both `orgUnitId` and the materialized `orgPath` lets us run prefix checks
// without an extra read (architecture §8.3 rule pattern).

import 'package:equatable/equatable.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

class RoleAssignment extends Equatable {
  const RoleAssignment({
    required this.id,
    required this.userId,
    required this.role,
    required this.orgUnitId,
    required this.orgPath,
    required this.validFrom,
    this.validTo,
    this.grantedBy,
  });

  final String id;
  final String userId;
  final UserRole role;

  /// Identifier of the `orgUnits/{id}` document this assignment scopes to.
  final String orgUnitId;

  /// Materialized path, e.g. `/ID/JB/BDG/SPPG-001`. Empty for national-scope
  /// roles when paired with a role whose `requiresOrgScope` is false.
  final String orgPath;

  final DateTime validFrom;
  final DateTime? validTo;
  final String? grantedBy;

  /// True iff `now` falls within the [validFrom, validTo] window.
  bool isActiveAt(DateTime now) {
    if (now.isBefore(validFrom)) return false;
    final to = validTo;
    if (to != null && now.isAfter(to)) return false;
    return true;
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        userId,
        role,
        orgUnitId,
        orgPath,
        validFrom,
        validTo,
        grantedBy,
      ];
}
