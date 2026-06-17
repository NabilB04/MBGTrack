// MBGTrack — DashboardRepository contract.
//
// Pure-Dart domain interface. The dashboard layer reads from the
// pre-aggregated `/aggregates/daily/...` projections described in
// architecture §7.6 — the client never aggregates raw collections
// (architecture §13.2). Phase 3 ships a mock implementation; Phase 5+
// swaps in the Firestore-backed repo without touching this contract.
//
// Every fallible boundary returns Either<Failure, T>.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';

abstract interface class DashboardRepository {
  /// Hot stream of the dashboard summary for [scope]. Emits a fresh
  /// snapshot whenever the underlying projection updates (Firestore
  /// snapshot listener in production; tickable mock in tests).
  ///
  /// Errors during streaming are wrapped as `Left(Failure)` and the
  /// stream stays alive — controllers decide whether to surface or retry.
  Stream<Either<Failure, DashboardSummary>> watchSummary(DashboardScope scope);

  /// One-shot read of the dashboard summary. Used by the splash → home
  /// warm-start path so the first frame paints before the live stream
  /// has emitted.
  Future<Either<Failure, DashboardSummary>> loadSummary(DashboardScope scope);

  /// Forces a re-read from source (bypassing any local cache). Wired to
  /// pull-to-refresh on the home page.
  Future<Either<Failure, DashboardSummary>> refreshSummary(
    DashboardScope scope,
  );
}
