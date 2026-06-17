// MBGTrack — Menu scope resolver.
//
// Maps an active [AuthSession] to the [MenuScope] its role is allowed to
// query. Centralized here so the controller, the per-role pages, and the
// tests all share one truth — and so the future Firestore-backed repo
// can rely on a vetted scope rather than re-deriving it from claims.
//
// Visibility (mirrors architecture §8.2 RBAC matrix):
//   superAdmin / regionalAdmin / auditor -> read-only across the org tree
//                                            below their orgPath.
//   sppgManager / nutritionist           -> RW on their SPPG.
//   kitchenStaff / logistics / vendor    -> R on their SPPG (the menu is
//                                            the production target).
//   schoolCoordinator                    -> R on the supplying SPPG's
//                                            menus (so the school can
//                                            display today's plan).
//   parent                               -> R on the child's school feed
//                                            (parent feed feature wires
//                                            in Phase 8; Phase 4 surfaces
//                                            the school scope).
//
// `sppgId` and `schoolId` are pulled from the active assignment when
// present. Phase 4 ships with `schoolId == null` for parent until the
// child link lands in Phase 8 — the parent route falls back to the
// orgPath-bounded read.

import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';

MenuScope resolveMenuScope(AuthSession session) {
  final role = session.role;
  final orgPath = session.orgPath.isEmpty ? '/' : session.orgPath;
  final orgUnitId = session.user.orgUnitId;

  switch (role) {
    case UserRole.superAdmin:
      return MenuScope(role: role, orgPath: '/');
    case UserRole.auditor:
    case UserRole.regionalAdmin:
      return MenuScope(role: role, orgPath: orgPath);
    case UserRole.sppgManager:
    case UserRole.nutritionist:
    case UserRole.kitchenStaff:
    case UserRole.logistics:
    case UserRole.vendor:
      return MenuScope(
        role: role,
        orgPath: orgPath,
        sppgId: orgUnitId.isEmpty ? null : orgUnitId,
      );
    case UserRole.schoolCoordinator:
      return MenuScope(
        role: role,
        orgPath: orgPath,
        // For schools, orgUnitId is the school doc id and the supplying
        // SPPG is implied by orgPath. Phase 5 attaches the explicit
        // sppgId once the school registry mapping lands.
        schoolId: orgUnitId.isEmpty ? null : orgUnitId,
      );
    case UserRole.parent:
      return MenuScope(role: role, orgPath: orgPath);
  }
}
