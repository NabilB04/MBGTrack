// MBGTrack — DashboardController.
//
// AsyncNotifier that owns the dashboard data lifecycle for the active
// scope:
//   - subscribes to the live stream so the home page rebuilds on every
//     projection update without bypassing the cache layer;
//   - exposes refresh() for pull-to-refresh, with previousData semantics
//     so the UI keeps showing the last good payload during the round trip;
//   - surfaces failures as AsyncError so the page can render an inline
//     banner rather than wiping the cards.

import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/core/logging/app_logger.dart';
import 'package:mbgtrack/features/dashboard/domain/dashboard_failures.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/usecases/load_dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/usecases/refresh_dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/presentation/providers/dashboard_providers.dart';

class DashboardController
    extends FamilyAsyncNotifier<DashboardSummary, DashboardScope> {
  StreamSubscription<DashboardSummary>? _sub;

  @override
  Future<DashboardSummary> build(DashboardScope arg) async {
    // Auto-cancel the upstream subscription whenever this provider is
    // disposed (route change, sign-out, scope swap).
    ref.onDispose(() {
      _sub?.cancel();
      _sub = null;
    });

    // Listen to the live stream. The first emission (which the mock yields
    // synchronously) becomes the AsyncData payload; later emissions update
    // state in place without flickering through AsyncLoading.
    final completer = Completer<DashboardSummary>();
    _sub?.cancel();
    _sub =
        ref.watch(dashboardSummaryStreamProvider(arg).stream).listen(
              (DashboardSummary value) {
                if (!completer.isCompleted) {
                  completer.complete(value);
                } else {
                  state = AsyncData<DashboardSummary>(value);
                }
              },
              onError: (Object error, StackTrace stack) {
                if (!completer.isCompleted) {
                  completer.completeError(error, stack);
                } else {
                  state = AsyncError<DashboardSummary>(error, stack);
                }
              },
            );
    return completer.future;
  }

  /// Forces a fresh read. Keeps the previous payload visible (via
  /// AsyncValue.guard's preserve-on-loading semantics) so the page
  /// doesn't wipe the cards while the refresh round-trips.
  Future<Either<Failure, DashboardSummary>> refresh() async {
    final useCase = ref.read(refreshDashboardSummaryProvider);
    state = AsyncLoading<DashboardSummary>().copyWithPrevious(state);
    final result = await useCase(arg);
    result.fold(
      (Failure f) {
        AppLogger.w(
          'DashboardController.refresh failed',
          error: f,
        );
        state = AsyncError<DashboardSummary>(f, StackTrace.current)
            .copyWithPrevious(state);
      },
      (DashboardSummary s) => state = AsyncData<DashboardSummary>(s),
    );
    return result;
  }

  /// One-shot reload (used after sign-in to skip the stream's first frame
  /// while the cache warms up).
  Future<Either<Failure, DashboardSummary>> reload() async {
    final useCase = ref.read(loadDashboardSummaryProvider);
    state = AsyncLoading<DashboardSummary>().copyWithPrevious(state);
    final result = await useCase(arg);
    result.fold(
      (Failure f) => state = AsyncError<DashboardSummary>(f, StackTrace.current)
          .copyWithPrevious(state),
      (DashboardSummary s) => state = AsyncData<DashboardSummary>(s),
    );
    return result;
  }
}

/// Family provider keyed by [DashboardScope]. Pages read this rather than
/// the raw stream provider so they get the controller's `refresh()` /
/// `reload()` action surface for free.
final AsyncNotifierProviderFamily<DashboardController, DashboardSummary,
        DashboardScope> dashboardControllerProvider =
    AsyncNotifierProvider.family<DashboardController, DashboardSummary,
        DashboardScope>(
  DashboardController.new,
  name: 'dashboardControllerProvider',
);

/// True for failures the user should react to (forbidden / projection
/// missing). UI uses this to decide between a soft inline banner and a
/// hard "no access" empty state.
bool isHardDashboardFailure(Object error) {
  return error is DashboardScopeForbiddenFailure ||
      error is DashboardProjectionMissingFailure;
}
