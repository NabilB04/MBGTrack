// MBGTrack — IncidentScope.
//
// Bounding context for incident reads. Every incident doc carries the
// materialized `orgPath` (architecture §7.1 sharding key + §8.3 security
// rule pattern), so reads must always filter by the caller's authorized
// scope. Mirrors `MenuScope` / `DashboardScope` exactly so the controller
// + tests can borrow the same idioms.
//
// Mapping (architecture §8.2 RBAC matrix — `feedback` row treated as the
// closest analogue to incidents):
//   superAdmin / regionalAdmin / auditor   → R subtree (read-only-ish;
//                                            triagers can verify/resolve)
//   sppgManager / nutritionist             → RW within their SPPG
//   kitchenStaff / logistics / vendor      → RW own (limited categories)
//   schoolCoordinator                      → RW own school
//   parent                                 → RW own (their child only)

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

class IncidentScope extends Equatable {
  const IncidentScope({
    required this.role,
    required this.orgPath,
    this.sppgId,
    this.schoolId,
    this.beneficiaryId,
  });

  final UserRole role;

  /// Materialized org path that bounds every read. Always includes a
  /// trailing scope segment ("/" for super/auditor, "/ID/JB" for region,
  /// "/ID/JB/BDG/SPPG-001" for SPPG, etc.).
  final String orgPath;

  /// SPPG when the scope resolves to one. Null for regional / national
  /// reads.
  final String? sppgId;

  /// School for the parent / school-coordinator lens.
  final String? schoolId;

  /// Beneficiary for the parent lens (Phase 8 wires it).
  final String? beneficiaryId;

  /// Roles that can author new reports. The architecture's RBAC matrix
  /// is more permissive on `feedback` writes than on operational data —
  /// even kitchen staff can flag a hygiene incident. We mirror that here.
  bool get canCreate {
    switch (role) {
      case UserRole.superAdmin:
      case UserRole.auditor:
        return false;
      case UserRole.regionalAdmin:
      case UserRole.sppgManager:
      case UserRole.nutritionist:
      case UserRole.kitchenStaff:
      case UserRole.logistics:
      case UserRole.vendor:
      case UserRole.schoolCoordinator:
      case UserRole.parent:
        return true;
    }
  }

  /// Roles that can transition status (verify / resolve / reject).
  bool get canTriage {
    switch (role) {
      case UserRole.superAdmin:
      case UserRole.regionalAdmin:
      case UserRole.sppgManager:
      case UserRole.nutritionist:
        return true;
      case UserRole.auditor:
      case UserRole.kitchenStaff:
      case UserRole.logistics:
      case UserRole.vendor:
      case UserRole.schoolCoordinator:
      case UserRole.parent:
        return false;
    }
  }

  @override
  List<Object?> get props => <Object?>[
        role,
        orgPath,
        sppgId,
        schoolId,
        beneficiaryId,
      ];
}
