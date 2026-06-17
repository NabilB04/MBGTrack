// MBGTrack — Menu providers.
//
// DI graph for the menu feature: repository -> use cases -> stream
// providers -> controller. Mirrors `dashboard_providers.dart` so adding
// a production (Firestore-backed) repository in Phase 5 means swapping a
// single binding (`menuRepositoryProvider`).
//
// Phase 4: bound to MockMenuRepository.

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:mbgtrack/features/menu/data/repositories/mock_menu_repository.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';
import 'package:mbgtrack/features/menu/domain/usecases/load_menu.dart';
import 'package:mbgtrack/features/menu/domain/usecases/load_menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/usecases/refresh_menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/usecases/watch_menu_plan.dart';
import 'package:mbgtrack/features/menu/presentation/scope/menu_scope_resolver.dart';

// ---- Repository -------------------------------------------------------------

/// The active menu repository. Phase 4 binds the mock implementation;
/// Phase 5 swaps it for `FirestoreMenuRepository`. Tests override this
/// provider directly.
final Provider<MenuRepository> menuRepositoryProvider = Provider<MenuRepository>(
  (Ref<MenuRepository> ref) => MockMenuRepository(),
  name: 'menuRepositoryProvider',
);

// ---- Use cases --------------------------------------------------------------

final Provider<WatchMenuPlan> watchMenuPlanProvider = Provider<WatchMenuPlan>(
  (Ref<WatchMenuPlan> ref) => WatchMenuPlan(ref.watch(menuRepositoryProvider)),
  name: 'watchMenuPlanProvider',
);

final Provider<LoadMenuPlan> loadMenuPlanProvider = Provider<LoadMenuPlan>(
  (Ref<LoadMenuPlan> ref) => LoadMenuPlan(ref.watch(menuRepositoryProvider)),
  name: 'loadMenuPlanProvider',
);

final Provider<RefreshMenuPlan> refreshMenuPlanProvider =
    Provider<RefreshMenuPlan>(
  (Ref<RefreshMenuPlan> ref) =>
      RefreshMenuPlan(ref.watch(menuRepositoryProvider)),
  name: 'refreshMenuPlanProvider',
);

final Provider<LoadMenu> loadMenuProvider = Provider<LoadMenu>(
  (Ref<LoadMenu> ref) => LoadMenu(ref.watch(menuRepositoryProvider)),
  name: 'loadMenuProvider',
);

// ---- Scope ------------------------------------------------------------------

/// Resolves the active [MenuScope] from the current session. Returns
/// `null` while the session is loading or there is no active session.
final Provider<MenuScope?> activeMenuScopeProvider = Provider<MenuScope?>(
  (Ref<MenuScope?> ref) {
    final session = ref.watch(currentSessionProvider);
    if (session == null) return null;
    return resolveMenuScope(session);
  },
  name: 'activeMenuScopeProvider',
);

// ---- Live stream ------------------------------------------------------------

/// Stream key combining a [MenuScope] + [MenuPeriod]. Equatable so that
/// providers cache properly when the same query repeats.
class MenuPlanQuery {
  const MenuPlanQuery({required this.scope, required this.period});

  final MenuScope scope;
  final MenuPeriod period;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MenuPlanQuery &&
        other.scope == scope &&
        other.period == period;
  }

  @override
  int get hashCode => Object.hash(scope, period);
}

/// Hot stream of the [MenuPlan] for the active scope + period. Family
/// keyed by [MenuPlanQuery] so widget tests can pass a stub directly.
final StreamProviderFamily<MenuPlan, MenuPlanQuery> menuPlanStreamProvider =
    StreamProvider.family<MenuPlan, MenuPlanQuery>(
  (Ref<AsyncValue<MenuPlan>> ref, MenuPlanQuery query) async* {
    final repo = ref.watch(menuRepositoryProvider);
    await for (final Either<Failure, MenuPlan> either
        in repo.watchPlan(scope: query.scope, period: query.period)) {
      yield either.fold(
        (Failure f) => throw f,
        (MenuPlan p) => p,
      );
    }
  },
  name: 'menuPlanStreamProvider',
);

/// Single-menu fetch keyed by `(scope, menuId)`. Used by the menu detail
/// page so it doesn't have to subscribe to the whole-period stream.
class MenuByIdQuery {
  const MenuByIdQuery({required this.scope, required this.menuId});
  final MenuScope scope;
  final String menuId;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MenuByIdQuery &&
        other.scope == scope &&
        other.menuId == menuId;
  }

  @override
  int get hashCode => Object.hash(scope, menuId);
}

final FutureProviderFamily<Menu, MenuByIdQuery> menuByIdProvider =
    FutureProvider.family<Menu, MenuByIdQuery>(
  (Ref<AsyncValue<Menu>> ref, MenuByIdQuery query) async {
    final useCase = ref.watch(loadMenuProvider);
    final result =
        await useCase(LoadMenuParams(scope: query.scope, menuId: query.menuId));
    return result.fold(
      (Failure f) => throw f,
      (Menu m) => m,
    );
  },
  name: 'menuByIdProvider',
);
