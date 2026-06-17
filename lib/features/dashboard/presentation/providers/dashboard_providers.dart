// MBGTrack — Dashboard providers.
//
// DI graph for the dashboard feature: repository -> use cases -> stream
// providers -> controller. Mirrors the layering used in
// lib/features/auth/presentation/providers/auth_providers.dart so adding a
// production (Firestore-backed) repository in Phase 5 means swapping a
// single binding (dashboardRepositoryProvider).
//
// Phase 3: bound to MockDashboardRepository.

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:mbgtrack/features/dashboard/data/repositories/mock_dashboard_repository.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mbgtrack/features/dashboard/domain/usecases/load_dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/usecases/refresh_dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/usecases/watch_dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/presentation/scope/dashboard_scope_resolver.dart';

// ---- Repository -------------------------------------------------------------

/// The active dashboard repository. Phase 3 binds the mock implementation;
/// Phase 5 swaps it for the Firestore-backed one. Tests override this
/// provider directly.
final Provider<DashboardRepository> dashboardRepositoryProvider =
    Provider<DashboardRepository>(
  (Ref<DashboardRepository> ref) => MockDashboardRepository(),
  name: 'dashboardRepositoryProvider',
);

// ---- Use cases --------------------------------------------------------------

final Provider<WatchDashboardSummary> watchDashboardSummaryProvider =
    Provider<WatchDashboardSummary>(
  (Ref<WatchDashboardSummary> ref) =>
      WatchDashboardSummary(ref.watch(dashboardRepositoryProvider)),
  name: 'watchDashboardSummaryProvider',
);

final Provider<LoadDashboardSummary> loadDashboardSummaryProvider =
    Provider<LoadDashboardSummary>(
  (Ref<LoadDashboardSummary> ref) =>
      LoadDashboardSummary(ref.watch(dashboardRepositoryProvider)),
  name: 'loadDashboardSummaryProvider',
);

final Provider<RefreshDashboardSummary> refreshDashboardSummaryProvider =
    Provider<RefreshDashboardSummary>(
  (Ref<RefreshDashboardSummary> ref) =>
      RefreshDashboardSummary(ref.watch(dashboardRepositoryProvider)),
  name: 'refreshDashboardSummaryProvider',
);

// ---- Scope ------------------------------------------------------------------

/// Resolves the active DashboardScope from the current session. Returns
/// `null` while the session is loading or there is no active session.
final Provider<DashboardScope?> activeDashboardScopeProvider =
    Provider<DashboardScope?>(
  (Ref<DashboardScope?> ref) {
    final session = ref.watch(currentSessionProvider);
    if (session == null) return null;
    return resolveDashboardScope(session);
  },
  name: 'activeDashboardScopeProvider',
);

// ---- Live stream ------------------------------------------------------------

/// Hot stream of the dashboard summary for the active scope. Family-keyed
/// by [DashboardScope] so passing a stub scope in widget tests is trivial.
final StreamProviderFamily<DashboardSummary, DashboardScope>
    dashboardSummaryStreamProvider =
    StreamProvider.family<DashboardSummary, DashboardScope>(
  (Ref<AsyncValue<DashboardSummary>> ref, DashboardScope scope) async* {
    final repo = ref.watch(dashboardRepositoryProvider);
    await for (final Either<Failure, DashboardSummary> either
        in repo.watchSummary(scope)) {
      yield either.fold(
        (Failure f) => throw f,
        (DashboardSummary s) => s,
      );
    }
  },
  name: 'dashboardSummaryStreamProvider',
);
