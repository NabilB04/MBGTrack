// MBGTrack — App Router.
//
// Wires up go_router with auth-aware redirects (Phase 2). Auth routes
// (/auth/login, /auth/otp) are public; everything else is protected.
// Per-feature subroutes will register alongside their feature folders in
// later phases under the /home shell.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/guards/auth_guard.dart';
import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/features/_placeholders/placeholder_not_found_page.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/presentation/pages/login_page.dart';
import 'package:mbgtrack/features/auth/presentation/pages/otp_verification_page.dart';
import 'package:mbgtrack/features/auth/presentation/pages/splash_page.dart';
import 'package:mbgtrack/features/dashboard/presentation/pages/home_dashboard_page.dart';
import 'package:mbgtrack/features/menu/presentation/pages/menu_akg_page.dart';
import 'package:mbgtrack/features/menu/presentation/pages/menu_detail_page.dart';
import 'package:mbgtrack/features/menu/presentation/pages/menu_page.dart';
import 'package:mbgtrack/features/scanner/presentation/pages/scanner_page.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>(
  (Ref<GoRouter> ref) {
    final guard = AuthGuard(ref);
    final refresh = GoRouterAuthRefreshNotifier(ref);
    ref.onDispose(refresh.dispose);

    return GoRouter(
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: true,
      refreshListenable: refresh,
      redirect: (context, state) => guard.redirect(state),
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.splash,
          name: AppRouteNames.splash,
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.authLogin,
          name: AppRouteNames.authLogin,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.authOtp,
          name: AppRouteNames.authOtp,
          builder: (context, state) {
            final extra = state.extra;
            if (extra is OtpChallenge) {
              return OtpVerificationPage(challenge: extra);
            }
            // Defensive: if a deep-link reaches /auth/otp without a
            // challenge object, send the user back to login.
            return const LoginPage();
          },
        ),

        // The protected app shell. HomeDashboardPage adapts to the active
        // session's role via buildDashboardLayout (architecture §2 + §6.10).
        // Per-feature subroutes register here in later phases.
        GoRoute(
          path: AppRoutes.home,
          name: AppRouteNames.home,
          builder: (context, state) => const HomeDashboardPage(),
        ),

        // Menu module (Phase 4 — School Menu): daily / weekly / monthly
        // tabs share one shell; detail and AKG pages are siblings keyed
        // by the menu doc id (architecture §5.3 routing tree).
        GoRoute(
          path: AppRoutes.menu,
          name: AppRouteNames.menu,
          builder: (context, state) => const MenuPage(),
        ),
        GoRoute(
          path: AppRoutes.menuDetail,
          name: AppRouteNames.menuDetail,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return MenuDetailPage(menuId: id);
          },
        ),
        GoRoute(
          path: AppRoutes.menuAkg,
          name: AppRouteNames.menuAkg,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return MenuAkgPage(menuId: id);
          },
        ),

        // AI Food Scanner (Phase 5). The scanner is reachable from the
        // cooking workflow's "scan finished portion" CTA (architecture
        // §6.5 + §12 two-tier inference) — `/cooking/scan` is the
        // canonical entry point per architecture §5.3.
        GoRoute(
          path: AppRoutes.cookingScan,
          name: AppRouteNames.cookingScan,
          builder: (context, state) => const ScannerPage(),
        ),
      ],
      errorBuilder: (context, state) =>
          PlaceholderNotFoundPage(uri: state.uri.toString()),
    );
  },
  name: 'appRouterProvider',
);
