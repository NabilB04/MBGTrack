// MBGTrack — MenuScope.
//
// Bounding context for menu reads. Every menu document carries the
// materialized `orgPath` (architecture §7.1 sharding key + §8.3 security
// rule pattern) so reads must always be filtered by the caller's
// authorized scope. This object captures that filter once for the
// repository / controller chain.
//
// Mapping (mirrors `dashboard_scope_resolver.dart`):
//   schoolCoordinator -> the SPPG that supplies the school
//                        (school view consumes its supplier's menus).
//   sppgManager / nutritionist / kitchen / logistics / vendor -> own SPPG.
//   parent            -> the school the child is enrolled in (read-only).
//   regional / super  -> regional or national rollup tree.
//   auditor           -> read-only national tree.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

class MenuScope extends Equatable {
  const MenuScope({
    required this.role,
    required this.orgPath,
    this.sppgId,
    this.schoolId,
  });

  final UserRole role;

  /// Materialized org path that bounds every read.
  final String orgPath;

  /// Concrete SPPG when the scope resolves to one. Null for regional /
  /// national / audit tree reads.
  final String? sppgId;

  /// Concrete school for the parent / school-coordinator lens (used by
  /// the parent feed in Phase 8).
  final String? schoolId;

  /// True when the caller may edit menus (drafts, approvals). The repository
  /// consumes this only as a hint for client-side gating; the authoritative
  /// check happens server-side.
  bool get canEdit {
    switch (role) {
      case UserRole.sppgManager:
      case UserRole.nutritionist:
        return true;
      // ignore: no_default_cases
      default:
        return false;
    }
  }

  @override
  List<Object?> get props => <Object?>[role, orgPath, sppgId, schoolId];
}
