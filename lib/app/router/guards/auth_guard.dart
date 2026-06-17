// MBGTrack — Auth route guard.
//
// Phase 2 wires real claim-based gating (architecture §5.3, §8.2):
//   - Unauthenticated users on protected routes => /auth/login
//   - Authenticated users on /auth/* => their role's home tab
//   - Splash redirects forward as soon as the auth stream resolves
//   - Role-restricted routes outside the user's RBAC scope => their home
//
// The router refreshes via [GoRouterAuthRefreshNotifier] so redirects fire
// on every auth state transition (sign-in, sign-out, role switch).

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:mbgtrack/features/auth/presentation/role_home.dart';

class AuthGuard {
  AuthGuard(this._ref);

  final Ref _ref;

  /// go_router redirect callback. Returns the target path or `null` for
  /// "no redirect".
  String? redirect(GoRouterState state) {
    final auth = _ref.read(authStateProvider);
    final location = state.matchedLocation;

    final isAuthRoute = location.startsWith('/auth');
    final isSplash = location == AppRoutes.splash;

    return auth.when<String?>(
      loading: () => isSplash ? null : AppRoutes.splash,
      error: (_, __) => isAuthRoute ? null : AppRoutes.authLogin,
      data: (AuthSession? session) {
        if (session == null) {
          if (isAuthRoute) return null;
          return AppRoutes.authLogin;
        }

        if (isSplash || isAuthRoute) {
          return RoleHome.pathFor(session.user.role);
        }

        if (!RoleHome.isAllowed(session.user.role, location)) {
          return RoleHome.pathFor(session.user.role);
        }

        return null;
      },
    );
  }
}

/// Bridges Riverpod's [authStateProvider] to a Flutter [Listenable] so
/// go_router's `refreshListenable` re-runs the redirect when auth state
/// changes (architecture §10.4 cross-cutting state).
class GoRouterAuthRefreshNotifier extends ChangeNotifier {
  GoRouterAuthRefreshNotifier(Ref ref) {
    _sub = ref.listen<AsyncValue<AuthSession?>>(
      authStateProvider,
      (_, __) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AsyncValue<AuthSession?>> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
