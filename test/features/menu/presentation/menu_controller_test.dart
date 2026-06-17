// MBGTrack — MenuController tests.
//
// Verifies that the controller:
//   - emits the live stream's first snapshot as AsyncData;
//   - propagates upstream emissions to state;
//   - refresh() re-runs the use case and updates the state;
//   - refresh() failures surface AsyncError but keep previous data.

import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/menu/data/fixtures/menu_fixtures.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';
import 'package:mbgtrack/features/menu/presentation/controllers/menu_controller.dart';
import 'package:mbgtrack/features/menu/presentation/providers/menu_providers.dart';

void main() {
  const scope = MenuScope(
    role: UserRole.sppgManager,
    orgPath: '/ID/JB/BDG/SPPG-001',
    sppgId: 'org-sppg-001',
  );
  final period = MenuPeriod.weekly(DateTime(2026, 6, 10));
  final query = MenuPlanQuery(scope: scope, period: period);

  ProviderContainer makeContainer(MenuRepository repo) {
    final container = ProviderContainer(
      overrides: <Override>[menuRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('build() yields the first emission as AsyncData', () async {
    final repo = _FakeRepo();
    final container = makeContainer(repo);
    final value = await container.read(menuControllerProvider(query).future);
    expect(value.menus, isNotEmpty);
  });

  test('upstream emissions update the controller state', () async {
    final repo = _FakeRepo();
    final container = makeContainer(repo);
    await container.read(menuControllerProvider(query).future);

    repo.pushNew(now: DateTime(2026, 6, 10, 13));
    // Yield a microtask so the StreamProvider forwards the update.
    await Future<void>.delayed(Duration.zero);

    final state = container.read(menuControllerProvider(query));
    expect(state.valueOrNull?.refreshedAt, DateTime(2026, 6, 10, 13));
  });

  test('refresh() updates state with the use case result', () async {
    final repo = _FakeRepo();
    final container = makeContainer(repo);
    await container.read(menuControllerProvider(query).future);

    repo.refreshClock = DateTime(2026, 6, 10, 14, 30);
    final result =
        await container.read(menuControllerProvider(query).notifier).refresh();
    expect(result.isRight(), isTrue);
    final state = container.read(menuControllerProvider(query));
    expect(state.valueOrNull?.refreshedAt, DateTime(2026, 6, 10, 14, 30));
  });

  test('refresh() failure surfaces AsyncError but keeps previous data',
      () async {
    final repo = _FakeRepo();
    final container = makeContainer(repo);
    final initial = await container.read(menuControllerProvider(query).future);

    repo.refreshFailure = const MenuNotFoundFailure(message: 'no projection');
    await container.read(menuControllerProvider(query).notifier).refresh();
    final state = container.read(menuControllerProvider(query));
    expect(state.hasError, isTrue);
    expect(state.valueOrNull?.menus.length, initial.menus.length);
    expect(isHardMenuFailure(state.error!), isTrue);
  });
}

/// Minimal repository that produces a real [MenuPlan] via the fixture
/// builder. Lets us test the controller end-to-end without depending on
/// timing semantics of [MockMenuRepository].
class _FakeRepo implements MenuRepository {
  _FakeRepo();

  MenuPlan _seed = buildMockMenuPlan(
    scope: const MenuScope(
      role: UserRole.sppgManager,
      orgPath: '/ID/JB/BDG/SPPG-001',
      sppgId: 'org-sppg-001',
    ),
    period: MenuPeriod(
      kind: MenuPeriodKind.weekly,
      referenceDate: DateTime(2026, 6, 10),
    ),
    now: DateTime(2026, 6, 10),
  );

  final StreamController<Either<Failure, MenuPlan>> _streamCtl =
      StreamController<Either<Failure, MenuPlan>>.broadcast();

  DateTime? refreshClock;
  Failure? refreshFailure;

  MenuPlan _buildPlan(DateTime now) {
    return buildMockMenuPlan(
      scope: const MenuScope(
        role: UserRole.sppgManager,
        orgPath: '/ID/JB/BDG/SPPG-001',
        sppgId: 'org-sppg-001',
      ),
      period: MenuPeriod.weekly(DateTime(2026, 6, 10)),
      now: now,
    );
  }

  void pushNew({required DateTime now}) {
    final plan = _buildPlan(now);
    _seed = plan;
    _streamCtl.add(Right<Failure, MenuPlan>(plan));
  }

  @override
  Stream<Either<Failure, MenuPlan>> watchPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) {
    // Mirror the dashboard test pattern: emit the seed synchronously then
    // forward broadcast-stream updates. Listeners attach after `build()`
    // calls `ref.watch(...stream)`, so a plain broadcast stream would drop
    // the seed and `build()` would hang forever.
    return Stream<Either<Failure, MenuPlan>>.value(
      Right<Failure, MenuPlan>(_seed),
    ).asyncExpand(
      (Either<Failure, MenuPlan> first) async* {
        yield first;
        yield* _streamCtl.stream;
      },
    );
  }

  @override
  Future<Either<Failure, MenuPlan>> loadPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async {
    return Right<Failure, MenuPlan>(_buildPlan(DateTime(2026, 6, 10)));
  }

  @override
  Future<Either<Failure, MenuPlan>> refreshPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async {
    if (refreshFailure != null) {
      final f = refreshFailure!;
      refreshFailure = null;
      return Left<Failure, MenuPlan>(f);
    }
    final clock = refreshClock ?? DateTime(2026, 6, 10);
    refreshClock = null;
    return Right<Failure, MenuPlan>(_buildPlan(clock));
  }

  @override
  Future<Either<Failure, Menu>> loadMenu({
    required MenuScope scope,
    required String menuId,
  }) async {
    return Left<Failure, Menu>(
      const MenuNotFoundFailure(message: 'unused in tests'),
    );
  }
}
