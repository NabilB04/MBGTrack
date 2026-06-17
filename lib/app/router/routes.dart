// MBGTrack — Route registry.
//
// Centralized path + name constants for every top-level route. Real route
// declarations live in lib/app/router/app_router.dart (and per-feature route
// files added later). Keeping names here lets feature code reference routes
// without circular imports back to the router.
//
// Route shape mirrors plans/architecture.md §5.3.

abstract final class AppRoutes {
  // Auth
  static const String authLogin = '/auth/login';
  static const String authOtp = '/auth/otp';

  // Shell tabs (resolved per-role at runtime)
  static const String home = '/home';
  static const String menu = '/menu';
  static const String menuDetail = '/menu/:id';
  static const String menuAkg = '/menu/:id/akg';

  static const String procurement = '/procurement';
  static const String purchaseOrder = '/procurement/po/:id';

  static const String cooking = '/cooking';
  static const String cookingScan = '/cooking/scan';

  static const String distribution = '/distribution';
  static const String distributionTrip = '/distribution/trip/:id';

  static const String school = '/school';
  static const String schoolHeadcount = '/school/:id/headcount';
  static const String schoolDistribute = '/school/:id/distribute';

  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String sync = '/sync';

  // Misc
  static const String splash = '/';
  static const String notFound = '/404';
}

/// Named route identifiers (used for `context.goNamed(...)`).
abstract final class AppRouteNames {
  static const String authLogin = 'auth.login';
  static const String authOtp = 'auth.otp';

  static const String home = 'home';
  static const String menu = 'menu';
  static const String menuDetail = 'menu.detail';
  static const String menuAkg = 'menu.akg';

  static const String procurement = 'procurement';
  static const String purchaseOrder = 'procurement.po';

  static const String cooking = 'cooking';
  static const String cookingScan = 'cooking.scan';

  static const String distribution = 'distribution';
  static const String distributionTrip = 'distribution.trip';

  static const String school = 'school';
  static const String schoolHeadcount = 'school.headcount';
  static const String schoolDistribute = 'school.distribute';

  static const String reports = 'reports';
  static const String settings = 'settings';
  static const String sync = 'sync';

  static const String splash = 'splash';
  static const String notFound = 'not_found';
}
