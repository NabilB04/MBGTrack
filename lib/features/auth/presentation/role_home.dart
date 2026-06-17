// MBGTrack — Role home registry.
//
// Single place to map a UserRole to its landing tab + the navigation
// surface a user with that role is allowed to reach. Phase 2 only needs
// the home destination so the route guard can deep-link a freshly signed
// in user; later phases extend [allowedRoutes] to enforce the RBAC matrix
// (architecture §8.2).

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

abstract final class RoleHome {
  /// Default landing path for a given role.
  ///
  /// All roles share the `/home` shell in Phase 3; this map exists so we
  /// can override per-role in later phases (e.g., parents jump straight to
  /// the child feed, auditors land on the trail viewer) without touching
  /// the guard.
  static String pathFor(UserRole role) => switch (role) {
        UserRole.superAdmin => AppRoutes.home,
        UserRole.regionalAdmin => AppRoutes.home,
        UserRole.sppgManager => AppRoutes.home,
        UserRole.nutritionist => AppRoutes.home,
        UserRole.kitchenStaff => AppRoutes.home,
        UserRole.logistics => AppRoutes.home,
        UserRole.schoolCoordinator => AppRoutes.home,
        UserRole.parent => AppRoutes.home,
        UserRole.auditor => AppRoutes.home,
        UserRole.vendor => AppRoutes.home,
      };

  /// Top-level route prefixes the role is allowed to reach. Used by the
  /// guard to bounce a user away from a route their RBAC scope doesn't
  /// permit (architecture §8.2 RBAC+ABAC matrix).
  ///
  /// Phase 2 keeps this generous (everyone may visit `/home`, `/settings`,
  /// `/sync`); each subsequent feature phase narrows the matrix as routes
  /// come online.
  static List<String> allowedRoutePrefixes(UserRole role) {
    const String home = AppRoutes.home;
    const String settings = AppRoutes.settings;
    const String sync = AppRoutes.sync;
    const String reports = AppRoutes.reports;
    const String menu = AppRoutes.menu;
    const String procurement = AppRoutes.procurement;
    const String cooking = AppRoutes.cooking;
    const String distribution = AppRoutes.distribution;
    const String school = AppRoutes.school;

    switch (role) {
      case UserRole.superAdmin:
      case UserRole.regionalAdmin:
        return <String>[
          home, menu, procurement, cooking, distribution, school,
          reports, settings, sync,
        ];
      case UserRole.sppgManager:
        return <String>[
          home, menu, procurement, cooking, distribution, reports,
          settings, sync,
        ];
      case UserRole.nutritionist:
        return <String>[home, menu, reports, settings, sync];
      case UserRole.kitchenStaff:
        return <String>[home, cooking, settings, sync];
      case UserRole.logistics:
        return <String>[home, distribution, settings, sync];
      case UserRole.schoolCoordinator:
        return <String>[home, school, settings, sync];
      case UserRole.parent:
        return <String>[home, settings];
      case UserRole.auditor:
        return <String>[home, reports, settings];
      case UserRole.vendor:
        return <String>[home, procurement, settings, sync];
    }
  }

  static bool isAllowed(UserRole role, String location) {
    final prefixes = allowedRoutePrefixes(role);
    for (final prefix in prefixes) {
      if (location == prefix || location.startsWith('$prefix/')) return true;
    }
    return false;
  }
}
