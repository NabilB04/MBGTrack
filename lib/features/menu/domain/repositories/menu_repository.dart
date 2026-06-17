// MBGTrack — MenuRepository contract.
//
// Pure-Dart domain interface for the menu bounded context. Phase 4 ships
// a mock implementation that pulls deterministic fixtures; Phase 5 swaps
// in the Firestore-backed repository (`menuPlans/{planId}` collection in
// architecture §7.2) without touching this contract.
//
// Every fallible boundary returns `Either<Failure, T>`.
//
// Scope contract:
//   - The caller passes a [MenuScope] resolved from the active session.
//     The repository never inspects auth itself; that lives upstream in
//     the resolver.
//   - Reads outside the caller's `orgPath` must surface
//     [MenuScopeForbiddenFailure] (server-enforced; the mock simulates it
//     via a `forbiddenScopes` knob).

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';

abstract interface class MenuRepository {
  /// Hot stream of the [MenuPlan] for [period] in [scope]. Emits a fresh
  /// snapshot whenever any underlying menu doc changes (Firestore listener
  /// in production, tickable mock in tests).
  ///
  /// Errors during streaming are wrapped as `Left(Failure)`; the stream
  /// stays alive so controllers can decide whether to retry.
  Stream<Either<Failure, MenuPlan>> watchPlan({
    required MenuScope scope,
    required MenuPeriod period,
  });

  /// One-shot read for the same query. Used for warm-start so the first
  /// frame paints before the live stream emits.
  Future<Either<Failure, MenuPlan>> loadPlan({
    required MenuScope scope,
    required MenuPeriod period,
  });

  /// Forces a fresh read (bypasses any client cache). Wired to
  /// pull-to-refresh on the menu screens.
  Future<Either<Failure, MenuPlan>> refreshPlan({
    required MenuScope scope,
    required MenuPeriod period,
  });

  /// Single-menu read by its document id. Drives the menu detail screen
  /// so we don't re-derive the menu from a list snapshot.
  Future<Either<Failure, Menu>> loadMenu({
    required MenuScope scope,
    required String menuId,
  });
}
