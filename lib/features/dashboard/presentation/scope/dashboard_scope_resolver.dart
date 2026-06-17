// MBGTrack — Dashboard scope resolver.
//
// Maps an active AuthSession to the DashboardScope its role is allowed to
// query. Centralized here so the controller, the per-role pages, and the
// tests all share one truth — and so the future Firestore-backed repo can
// rely on a vetted scope rather than re-deriving it from claims.
//
// Mapping (architecture §2 + §8.2):
//   superAdmin       -> national  (orgPath = "/")
//   regionalAdmin    -> region    (orgPath from session)
//   sppgManager      -> sppg
//   nutritionist     -> sppg
//   kitchenStaff     -> sppg
//   logistics        -> sppg
//   vendor           -> sppg
//   schoolCoordinator-> school
//   parent           -> beneficiary
//   auditor          -> audit     (read-only national tree)
//
// `orgUnitId` and `beneficiaryId` are pulled from the active assignment.
// Phase 3 ships with `beneficiaryId == null` for parents (we'll wire the
// child link in Phase 8 — Parent Engagement).

import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';

DashboardScope resolveDashboardScope(AuthSession session) {
  final role = session.role;
  final orgPath = session.orgPath.isEmpty ? '/' : session.orgPath;
  final orgUnitId = session.user.orgUnitId;

  switch (role) {
    case UserRole.superAdmin:
      return DashboardScope(
        kind: DashboardScopeKind.national,
        role: role,
        orgPath: '/',
      );
    case UserRole.regionalAdmin:
      return DashboardScope(
        kind: DashboardScopeKind.region,
        role: role,
        orgPath: orgPath,
        orgUnitId: orgUnitId,
      );
    case UserRole.sppgManager:
    case UserRole.nutritionist:
    case UserRole.kitchenStaff:
    case UserRole.logistics:
    case UserRole.vendor:
      return DashboardScope(
        kind: DashboardScopeKind.sppg,
        role: role,
        orgPath: orgPath,
        orgUnitId: orgUnitId,
      );
    case UserRole.schoolCoordinator:
      return DashboardScope(
        kind: DashboardScopeKind.school,
        role: role,
        orgPath: orgPath,
        orgUnitId: orgUnitId,
      );
    case UserRole.parent:
      return DashboardScope(
        kind: DashboardScopeKind.beneficiary,
        role: role,
        orgPath: orgPath,
        orgUnitId: orgUnitId,
        // beneficiaryId resolved later (Phase 8).
      );
    case UserRole.auditor:
      return DashboardScope(
        kind: DashboardScopeKind.audit,
        role: role,
        orgPath: orgPath.isEmpty ? '/' : orgPath,
        orgUnitId: orgUnitId,
      );
  }
}
