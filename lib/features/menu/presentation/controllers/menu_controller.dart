// MBGTrack — MenuController.
//
// AsyncNotifier owning the lifecycle of the menu plan for one
// (scope, period) tuple:
//   - subscribes to the live stream so the menu screens rebuild when an
//     approval workflow updates a menu doc;
//   - exposes refresh() for pull-to-refresh with `copyWithPrevious` so the
//     UI keeps its last good payload during the round-trip;
//   - surfaces failures as AsyncError so the page can render a soft
//     banner without wiping the cards.
//
// Mirrors the dashboard's controller layering exactly so the pages can
// share visual idioms.

import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/core/logging/app_logger.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';
import 'package:mbgtrack/features/menu/domain/usecases/load_menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/usecases/refresh_menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/usecases/watch_menu_plan.dart';
import 'package:mbgtrack/features/menu/presentation/providers/menu_providers.dart';

class MenuController
    extends FamilyAsyncNotifier<MenuPlan, MenuPlanQuery> {
  StreamSubscription<MenuPlan>? _sub;

  @override
  Future<MenuPlan> build(MenuPlanQuery arg) async {
    ref.onDispose(() {
      _sub?.cancel();
      _sub = null;
    });

    final completer = Completer<MenuPlan>();
    _sub?.cancel();
    _sub = ref.watch(menuPlanStreamProvider(arg).stream).listen(
      (MenuPlan value) {
        if (!completer.isCompleted) {
          completer.complete(value);
        } else {
          state = AsyncData<MenuPlan>(value);
        }
      },
      onError: (Object error, StackTrace stack) {
        if (!completer.isCompleted) {
          completer.completeError(error, stack);
        } else {
          state = AsyncError<MenuPlan>(error, stack).copyWithPrevious(state);
        }
      },
    );
    return completer.future;
  }

  /// Forces a fresh read. Keeps the previous payload visible
  /// (`copyWithPrevious`) so the page doesn't wipe the cards while the
  /// refresh round-trips.
  Future<Either<Failure, MenuPlan>> refresh() async {
    final useCase = ref.read(refreshMenuPlanProvider);
    state = AsyncLoading<MenuPlan>().copyWithPrevious(state);
    final result = await useCase(
      WatchMenuPlanParams(scope: arg.scope, period: arg.period),
    );
    result.fold(
      (Failure f) {
        AppLogger.w('MenuController.refresh failed', error: f);
        state = AsyncError<MenuPlan>(f, StackTrace.current)
            .copyWithPrevious(state);
      },
      (MenuPlan p) => state = AsyncData<MenuPlan>(p),
    );
    return result;
  }

  /// One-shot reload (used after sign-in / period change to skip the
  /// stream's first frame while the cache warms up).
  Future<Either<Failure, MenuPlan>> reload() async {
    final useCase = ref.read(loadMenuPlanProvider);
    state = AsyncLoading<MenuPlan>().copyWithPrevious(state);
    final result = await useCase(
      WatchMenuPlanParams(scope: arg.scope, period: arg.period),
    );
    result.fold(
      (Failure f) => state = AsyncError<MenuPlan>(f, StackTrace.current)
          .copyWithPrevious(state),
      (MenuPlan p) => state = AsyncData<MenuPlan>(p),
    );
    return result;
  }
}

/// Family keyed by [MenuPlanQuery]. Pages read this rather than the raw
/// stream provider so they get the controller's `refresh()` / `reload()`
/// action surface for free.
final AsyncNotifierProviderFamily<MenuController, MenuPlan, MenuPlanQuery>
    menuControllerProvider =
    AsyncNotifierProvider.family<MenuController, MenuPlan, MenuPlanQuery>(
  MenuController.new,
  name: 'menuControllerProvider',
);

/// True for failures the user should react to (forbidden / not-found /
/// AKG-rule-missing). UI uses this to decide between a soft inline banner
/// and a hard "no access / no data" empty state.
bool isHardMenuFailure(Object error) {
  return error is MenuScopeForbiddenFailure ||
      error is MenuNotFoundFailure ||
      error is AkgRuleMissingFailure;
}
