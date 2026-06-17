// MBGTrack — Tests for DashboardController.
//
// Stand up a ProviderContainer with the dashboardRepositoryProvider
// overridden to a fake, then drive the controller through its public
// surface (build / refresh / reload).

import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/dashboard/domain/dashboard_failures.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mbgtrack/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:mbgtrack/features/dashboard/presentation/providers/dashboard_providers.dart';

class _FakeDashboardRepository implements DashboardRepository {
  _FakeDashboardRepository(this._summary);

  DashboardSummary _summary;
  Failure? failureMode;
  int loadCalls = 0;
  int refreshCalls = 0;
  int watchCalls = 0;

  final StreamController<Either<Failure, DashboardSummary>> _ctrl =
      StreamController<Either<Failure, DashboardSummary>>.broadcast();

  void push(DashboardSummary summary) {
    _summary = summary;
    _ctrl.add(Right<Failure, DashboardSummary>(summary));
  }

  void pushError(Failure failure) {
    _ctrl.add(Left<Failure, DashboardSummary>(failure));
  }

  Future<void> dispose() => _ctrl.close();

  @override
  Stream<Either<Failure, DashboardSummary>> watchSummary(DashboardScope scope) {
    watchCalls++;
    // Emit the seed value synchronously like the real mock repo does.
    return Stream<Either<Failure, DashboardSummary>>.value(
      Right<Failure, DashboardSummary>(_summary),
    ).asyncExpand(
      (Either<Failure, DashboardSummary> first) async* {
        yield first;
        yield* _ctrl.stream;
      },
    );
  }

  @override
  Future<Either<Failure, DashboardSummary>> loadSummary(DashboardScope scope) async {
    loadCalls++;
    if (failureMode != null) return Left<Failure, DashboardSummary>(failureMode!);
    return Right<Failure, DashboardSummary>(_summary);
  }

  @override
  Future<Either<Failure, DashboardSummary>> refreshSummary(
    DashboardScope scope,
  ) async {
    refreshCalls++;
    if (failureMode != null) return Left<Failure, DashboardSummary>(failureMode!);
    return Right<Failure, DashboardSummary>(_summary);
  }
}

DashboardScope _scope() => const DashboardScope(
      kind: DashboardScopeKind.national,
      role: UserRole.superAdmin,
      orgPath: '/',
    );

DashboardSummary _summaryAt(DateTime at) =>
    DashboardSummary(scope: _scope(), refreshedAt: at);

void main() {
  late _FakeDashboardRepository fake;
  late ProviderContainer container;

  setUp(() {
    fake = _FakeDashboardRepository(_summaryAt(DateTime(2026, 1, 1, 9)));
    container = ProviderContainer(
      overrides: <Override>[
        dashboardRepositoryProvider.overrideWithValue(fake),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await fake.dispose();
  });

  test('build() yields the first emission as AsyncData', () async {
    final scope = _scope();
    final result = await container.read(
      dashboardControllerProvider(scope).future,
    );
    expect(result.refreshedAt, DateTime(2026, 1, 1, 9));
    expect(fake.watchCalls, 1);
  });

  test('upstream emissions update the controller state', () async {
    final scope = _scope();
    await container.read(dashboardControllerProvider(scope).future);

    final later = _summaryAt(DateTime(2026, 1, 1, 10));
    fake.push(later);
    await Future<void>.delayed(Duration.zero);

    final state = container.read(dashboardControllerProvider(scope));
    expect(state.value?.refreshedAt, DateTime(2026, 1, 1, 10));
  });

  test('refresh() calls refreshSummary and updates state', () async {
    final scope = _scope();
    await container.read(dashboardControllerProvider(scope).future);

    fake.push(_summaryAt(DateTime(2026, 1, 1, 11)));
    final result = await container
        .read(dashboardControllerProvider(scope).notifier)
        .refresh();

    expect(result.isRight(), isTrue);
    expect(fake.refreshCalls, 1);
  });

  test('refresh() failure surfaces AsyncError but keeps previous data',
      () async {
    final scope = _scope();
    await container.read(dashboardControllerProvider(scope).future);

    fake.failureMode = const DashboardProjectionMissingFailure(
      message: 'no projection',
    );
    final result = await container
        .read(dashboardControllerProvider(scope).notifier)
        .refresh();

    expect(result.isLeft(), isTrue);
    final state = container.read(dashboardControllerProvider(scope));
    expect(state.hasError, isTrue);
    // The controller uses copyWithPrevious so the prior payload survives.
    expect(state.valueOrNull, isNotNull);
  });

  test('isHardDashboardFailure flags forbidden + missing-projection failures',
      () {
    expect(
      isHardDashboardFailure(
        const DashboardScopeForbiddenFailure(message: 'nope'),
      ),
      isTrue,
    );
    expect(
      isHardDashboardFailure(
        const DashboardProjectionMissingFailure(message: 'gone'),
      ),
      isTrue,
    );
    expect(
      isHardDashboardFailure(const NetworkFailure(message: 'flaky')),
      isFalse,
    );
  });
}
