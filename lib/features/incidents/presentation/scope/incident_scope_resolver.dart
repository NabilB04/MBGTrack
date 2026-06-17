// MBGTrack — Incident scope resolver.
//
// Maps an active [AuthSession] to the [IncidentScope] its role is
// allowed to query. Centralized here so the controller, the per-role
// pages, and the tests share one source of truth — and so the future
// Firestore-backed repo can rely on a vetted scope rather than
// re-deriving it from claims.
//
// Mapping (mirrors architecture §8.2 RBAC matrix):
//   superAdmin                            -> '/'  (national tree)
//   regionalAdmin / auditor               -> session.orgPath subtree
//   sppgManager / nutritionist /
//   kitchenStaff / logistics / vendor     -> own SPPG
//   schoolCoordinator                     -> own school (orgUnitId)
//   parent                                -> own orgPath (Phase 8 wires
//                                            beneficiaryId)

import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';

IncidentScope resolveIncidentScope(AuthSession session) {
  final role = session.role;
  final orgPath = session.orgPath.isEmpty ? '/' : session.orgPath;
  final orgUnitId = session.user.orgUnitId;

  switch (role) {
    case UserRole.superAdmin:
      return IncidentScope(role: role, orgPath: '/');
    case UserRole.auditor:
    case UserRole.regionalAdmin:
      return IncidentScope(role: role, orgPath: orgPath);
    case UserRole.sppgManager:
    case UserRole.nutritionist:
    case UserRole.kitchenStaff:
    case UserRole.logistics:
    case UserRole.vendor:
      return IncidentScope(
        role: role,
        orgPath: orgPath,
        sppgId: orgUnitId.isEmpty ? null : orgUnitId,
      );
    case UserRole.schoolCoordinator:
      return IncidentScope(
        role: role,
        orgPath: orgPath,
        schoolId: orgUnitId.isEmpty ? null : orgUnitId,
      );
    case UserRole.parent:
      return IncidentScope(role: role, orgPath: orgPath);
  }
}
