// MBGTrack — MockMenuRepository.
//
// Phase 4 stand-in for the Firestore-backed repository. Implements the
// full [MenuRepository] contract on top of the deterministic fixture
// builder so the daily / weekly / monthly screens render real-looking
// data per scope before any backend wiring exists.
//
// Behavior modeled on the production target:
//   - watchPlan() emits the current snapshot synchronously and re-emits
//     every [tickInterval] (variant nudges score + a single menu's
//     timestamp so the UI exercises stream-driven rebuilds).
//   - loadPlan() / refreshPlan() return a Future, optionally with
//     simulated network latency.
//   - forbiddenScopes / missingScopes let tests force specific failure
//     paths (forbidden, projection-missing).
//
// The shape mirrors what the Firestore implementation will do in Phase 5,
// so swapping the binding in `menu_providers.dart` is a one-line change.

import 'dart:async';

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/menu/data/fixtures/menu_fixtures.dart';
import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';

class MockMenuRepository implements MenuRepository {
  MockMenuRepository({
    this.tickInterval = const Duration(seconds: 30),
    this.simulatedLatency = const Duration(milliseconds: 220),
    Set<UserRole>? forbiddenRoles,
    Set<UserRole>? missingRoles,
    AgeBand defaultAgeBand = AgeBand.primary,
    DateTime Function()? clock,
  })  : _forbiddenRoles = forbiddenRoles ?? const <UserRole>{},
        _missingRoles = missingRoles ?? const <UserRole>{},
        _defaultAgeBand = defaultAgeBand,
        _clock = clock ?? DateTime.now;

  final Duration tickInterval;
  final Duration simulatedLatency;
  final Set<UserRole> _forbiddenRoles;
  final Set<UserRole> _missingRoles;
  final AgeBand _defaultAgeBand;
  final DateTime Function() _clock;

  int _variant = 0;

  @override
  Stream<Either<Failure, MenuPlan>> watchPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async* {
    final guard = _guard(scope);
    if (guard != null) {
      yield Left<Failure, MenuPlan>(guard);
      return;
    }
    yield Right<Failure, MenuPlan>(_buildPlan(scope, period));
    yield* Stream<void>.periodic(tickInterval).map<Either<Failure, MenuPlan>>((_) {
      _variant = (_variant + 1) % 1024;
      return Right<Failure, MenuPlan>(_buildPlan(scope, period));
    });
  }

  @override
  Future<Either<Failure, MenuPlan>> loadPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async {
    final guard = _guard(scope);
    if (guard != null) return Left<Failure, MenuPlan>(guard);
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return Right<Failure, MenuPlan>(_buildPlan(scope, period));
  }

  @override
  Future<Either<Failure, MenuPlan>> refreshPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async {
    final guard = _guard(scope);
    if (guard != null) return Left<Failure, MenuPlan>(guard);
    _variant = (_variant + 1) % 1024;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return Right<Failure, MenuPlan>(_buildPlan(scope, period));
  }

  @override
  Future<Either<Failure, Menu>> loadMenu({
    required MenuScope scope,
    required String menuId,
  }) async {
    final guard = _guard(scope);
    if (guard != null) return Left<Failure, Menu>(guard);
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final date = _dateFromMenuId(menuId);
    if (date == null) {
      return Left<Failure, Menu>(
        MenuNotFoundFailure(
          message: 'Menu id "$menuId" tidak dikenali oleh repo mock',
          code: 'menu/not-found',
        ),
      );
    }
    final menu = buildMockMenuForDate(
      date: date,
      scope: scope,
      ageBand: _defaultAgeBand,
    );
    if (menu == null) {
      return Left<Failure, Menu>(
        MenuNotFoundFailure(
          message: 'Tidak ada menu untuk $menuId',
          code: 'menu/not-found',
        ),
      );
    }
    return Right<Failure, Menu>(menu);
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  Failure? _guard(MenuScope scope) {
    if (_forbiddenRoles.contains(scope.role)) {
      return MenuScopeForbiddenFailure(
        message: 'Role ${scope.role.name} tidak diizinkan membaca menu',
        code: 'menu/scope-forbidden',
      );
    }
    if (_missingRoles.contains(scope.role)) {
      return MenuNotFoundFailure(
        message: 'Tidak ada plan menu untuk orgPath=${scope.orgPath}',
        code: 'menu/not-found',
      );
    }
    return null;
  }

  MenuPlan _buildPlan(MenuScope scope, MenuPeriod period) {
    final now = _clock().add(Duration(seconds: _variant));
    return buildMockMenuPlan(
      scope: scope,
      period: period,
      ageBand: _defaultAgeBand,
      now: now,
    );
  }

  /// Menu ids in fixtures look like `menu_{sppgId}_{YYYY-MM-DD}`.
  DateTime? _dateFromMenuId(String menuId) {
    final parts = menuId.split('_');
    if (parts.isEmpty) return null;
    final dateOps = parts.last;
    final segs = dateOps.split('-');
    if (segs.length != 3) return null;
    final y = int.tryParse(segs[0]);
    final m = int.tryParse(segs[1]);
    final d = int.tryParse(segs[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }
}
