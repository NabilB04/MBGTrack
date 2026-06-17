// MBGTrack — MockMenuRepository tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/menu/data/repositories/mock_menu_repository.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';

void main() {
  const sppgScope = MenuScope(
    role: UserRole.sppgManager,
    orgPath: '/ID/JB/BDG/SPPG-001',
    sppgId: 'org-sppg-001',
  );

  group('MockMenuRepository.loadPlan', () {
    test('returns a populated weekly plan for an SPPG scope', () async {
      final repo = MockMenuRepository(
        simulatedLatency: Duration.zero,
        clock: () => DateTime(2026, 6, 10),
      );
      final result = await repo.loadPlan(
        scope: sppgScope,
        period: MenuPeriod.weekly(DateTime(2026, 6, 10)),
      );
      expect(result.isRight(), isTrue);
      result.fold((_) => fail('expected Right'), (plan) {
        expect(plan.scope, sppgScope);
        // Mon..Sat (Sunday is skipped by the rotation).
        expect(plan.menus.length, 6);
        expect(plan.summary.daysCovered, 7);
        expect(plan.summary.daysWithMenu, 6);
      });
    });

    test('daily plan returns at most one menu', () async {
      final repo = MockMenuRepository(simulatedLatency: Duration.zero);
      final result = await repo.loadPlan(
        scope: sppgScope,
        period: MenuPeriod.daily(DateTime(2026, 6, 8)),
      );
      result.fold((_) => fail('expected Right'), (plan) {
        expect(plan.menus.length, lessThanOrEqualTo(1));
      });
    });

    test('forbidden roles surface MenuScopeForbiddenFailure', () async {
      final repo = MockMenuRepository(
        simulatedLatency: Duration.zero,
        forbiddenRoles: const <UserRole>{UserRole.parent},
      );
      const parentScope = MenuScope(
        role: UserRole.parent,
        orgPath: '/ID/JB',
      );
      final result = await repo.loadPlan(
        scope: parentScope,
        period: MenuPeriod.daily(DateTime(2026, 6, 8)),
      );
      result.fold(
        (failure) => expect(failure, isA<MenuScopeForbiddenFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('missing roles surface MenuNotFoundFailure', () async {
      final repo = MockMenuRepository(
        simulatedLatency: Duration.zero,
        missingRoles: const <UserRole>{UserRole.sppgManager},
      );
      final result = await repo.loadPlan(
        scope: sppgScope,
        period: MenuPeriod.weekly(DateTime(2026, 6, 10)),
      );
      result.fold(
        (failure) => expect(failure, isA<MenuNotFoundFailure>()),
        (_) => fail('expected Left'),
      );
    });
  });

  group('MockMenuRepository.watchPlan', () {
    test('emits the first snapshot synchronously', () async {
      final repo = MockMenuRepository(
        simulatedLatency: Duration.zero,
        tickInterval: const Duration(seconds: 30),
      );
      final stream = repo.watchPlan(
        scope: sppgScope,
        period: MenuPeriod.weekly(DateTime(2026, 6, 10)),
      );
      final first = await stream.first;
      expect(first.isRight(), isTrue);
    });

    test('emits a guard failure as Left when forbidden', () async {
      final repo = MockMenuRepository(
        simulatedLatency: Duration.zero,
        forbiddenRoles: const <UserRole>{UserRole.vendor},
      );
      const vendorScope = MenuScope(
        role: UserRole.vendor,
        orgPath: '/ID/JB/BDG/SPPG-001',
        sppgId: 'org-sppg-001',
      );
      final first = await repo
          .watchPlan(
            scope: vendorScope,
            period: MenuPeriod.daily(DateTime(2026, 6, 8)),
          )
          .first;
      expect(first.isLeft(), isTrue);
    });
  });

  group('MockMenuRepository.loadMenu', () {
    test('returns the menu for a valid id', () async {
      final repo = MockMenuRepository(simulatedLatency: Duration.zero);
      final result = await repo.loadMenu(
        scope: sppgScope,
        menuId: 'menu_org-sppg-001_2026-06-08',
      );
      result.fold(
        (_) => fail('expected Right'),
        (menu) {
          expect(menu.id, 'menu_org-sppg-001_2026-06-08');
          expect(menu.dateOps, '2026-06-08');
          expect(menu.meals, isNotEmpty);
        },
      );
    });

    test('returns MenuNotFoundFailure for an unparseable id', () async {
      final repo = MockMenuRepository(simulatedLatency: Duration.zero);
      final result = await repo.loadMenu(scope: sppgScope, menuId: 'garbage');
      result.fold(
        (failure) => expect(failure, isA<MenuNotFoundFailure>()),
        (_) => fail('expected Left'),
      );
    });
  });
}
