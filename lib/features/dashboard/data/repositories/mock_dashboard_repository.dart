// MBGTrack — MockDashboardRepository.
//
// Phase 3 stand-in for the Firestore-backed repository. Implements the
// full DashboardRepository contract on top of the deterministic fixture
// builder so the home page can render real-looking data per role/scope
// before any backend wiring exists.
//
// Behavior modeled on the production target:
//   - watchSummary() emits the current snapshot immediately and then
//     re-emits every [tickInterval] with a small variant nudge so the
//     UI exercises stream-driven rebuilds.
//   - loadSummary() / refreshSummary() return a Future, optionally with
//     simulated network latency.
//   - failureScopes / failureRoles let tests force specific error paths
//     (projection missing, scope forbidden, stale).
//
// The shape mirrors what the Firestore implementation will do in Phase 5,
// so swapping the binding in dashboard_providers.dart will be a one-line
// change.

import 'dart:async';
import 'dart:math' as math;

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/dashboard/data/fixtures/dashboard_fixtures.dart';
import 'package:mbgtrack/features/dashboard/domain/dashboard_failures.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/repositories/dashboard_repository.dart';

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    this.tickInterval = const Duration(seconds: 12),
    this.simulatedLatency = const Duration(milliseconds: 220),
    Set<DashboardScopeKind>? forbiddenScopes,
    Set<DashboardScopeKind>? missingScopes,
    DateTime Function()? clock,
  })  : _forbiddenScopes = forbiddenScopes ?? const <DashboardScopeKind>{},
        _missingScopes = missingScopes ?? const <DashboardScopeKind>{},
        _clock = clock ?? DateTime.now;

  /// How often `watchSummary` re-emits a refreshed snapshot.
  final Duration tickInterval;

  /// Latency added to load/refresh to simulate a network round-trip.
  final Duration simulatedLatency;

  final Set<DashboardScopeKind> _forbiddenScopes;
  final Set<DashboardScopeKind> _missingScopes;
  final DateTime Function() _clock;

  // Variant counter advances per tick so successive emissions differ
  // slightly (jittered KPIs); also used by tests to assert ordering.
  int _variant = 0;

  @override
  Stream<Either<Failure, DashboardSummary>> watchSummary(
    DashboardScope scope,
  ) async* {
    final guard = _guard(scope);
    if (guard != null) {
      yield Left<Failure, DashboardSummary>(guard);
      return;
    }
    // Emit the first snapshot synchronously so the UI's initial frame has
    // data without waiting a full tick.
    yield Right<Failure, DashboardSummary>(_buildSnapshot(scope));
    yield* Stream<void>.periodic(tickInterval).map<
        Either<Failure, DashboardSummary>>((_) {
      _variant = (_variant + 1) % 1024;
      return Right<Failure, DashboardSummary>(_buildSnapshot(scope));
    });
  }

  @override
  Future<Either<Failure, DashboardSummary>> loadSummary(
    DashboardScope scope,
  ) async {
    final guard = _guard(scope);
    if (guard != null) return Left<Failure, DashboardSummary>(guard);
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return Right<Failure, DashboardSummary>(_buildSnapshot(scope));
  }

  @override
  Future<Either<Failure, DashboardSummary>> refreshSummary(
    DashboardScope scope,
  ) async {
    final guard = _guard(scope);
    if (guard != null) return Left<Failure, DashboardSummary>(guard);
    // Pull-to-refresh advances the variant so the UI sees fresh numbers
    // even if the live stream tick hasn't fired yet.
    _variant = (_variant + 1) % 1024;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return Right<Failure, DashboardSummary>(_buildSnapshot(scope));
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  Failure? _guard(DashboardScope scope) {
    if (_forbiddenScopes.contains(scope.kind)) {
      return DashboardScopeForbiddenFailure(
        message: 'Scope ${scope.kind.name} is not authorized for ${scope.role}',
        code: 'dashboard/scope-forbidden',
      );
    }
    if (_missingScopes.contains(scope.kind)) {
      return DashboardProjectionMissingFailure(
        message:
            'No projection for scope=${scope.kind.name} orgPath=${scope.orgPath}',
        code: 'dashboard/projection-missing',
      );
    }
    return null;
  }

  DashboardSummary _buildSnapshot(DashboardScope scope) {
    // Slight jitter from variant so widgets exercise rebuild paths.
    final variant = math.max(0, _variant);
    return buildMockSummary(scope: scope, now: _clock(), variant: variant);
  }
}
