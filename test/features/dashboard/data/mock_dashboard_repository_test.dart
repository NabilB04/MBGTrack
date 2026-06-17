// MBGTrack — Tests for MockDashboardRepository.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/dashboard/data/repositories/mock_dashboard_repository.dart';
import 'package:mbgtrack/features/dashboard/domain/dashboard_failures.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';

DashboardScope _scope(
  DashboardScopeKind kind,
  UserRole role, {
  String orgPath = '/',
}) {
  return DashboardScope(kind: kind, role: role, orgPath: orgPath);
}

void main() {
  group('MockDashboardRepository.loadSummary', () {
    test('returns Right<DashboardSummary> for the national scope', () async {
      final repo = MockDashboardRepository(
        simulatedLatency: Duration.zero,
      );
      final result = await repo.loadSummary(
        _scope(DashboardScopeKind.national, UserRole.superAdmin),
      );
      expect(result.isRight(), isTrue);
      result.fold(
        (Failure _) => fail('expected Right'),
        (DashboardSummary s) {
          expect(s.todayStatus, isNotNull);
          expect(s.mealsDistributed, isNotNull);
          expect(s.schoolsMonitored, isNotNull);
          expect(s.nutritionScore, isNotNull);
          expect(s.activeIncident, isNotNull);
          expect(s.aiInsight, isNotNull);
        },
      );
    });

    test('parent (beneficiary scope) hides admin-only counters', () async {
      final repo = MockDashboardRepository(simulatedLatency: Duration.zero);
      final result = await repo.loadSummary(
        _scope(DashboardScopeKind.beneficiary, UserRole.parent),
      );
      result.fold(
        (Failure _) => fail('expected Right'),
        (DashboardSummary s) {
          expect(s.mealsDistributed, isNull, reason: 'parent should not see admin counters');
          expect(s.schoolsMonitored, isNull);
          expect(s.activeIncident, isNull);
          // Should still have today status, nutrition, and an insight.
          expect(s.todayStatus, isNotNull);
          expect(s.nutritionScore, isNotNull);
          expect(s.aiInsight, isNotNull);
        },
      );
    });

    test('vendor (sppg scope) hides nutrition and ai insight', () async {
      final repo = MockDashboardRepository(simulatedLatency: Duration.zero);
      final result = await repo.loadSummary(
        _scope(
          DashboardScopeKind.sppg,
          UserRole.vendor,
          orgPath: '/ID/JB/SPPG-1',
        ),
      );
      result.fold(
        (Failure _) => fail('expected Right'),
        (DashboardSummary s) {
          expect(s.nutritionScore, isNull);
          expect(s.aiInsight, isNull);
          expect(s.activeIncident, isNull, reason: 'vendor incident hidden');
          expect(s.todayStatus, isNotNull);
          expect(s.mealsDistributed, isNotNull);
        },
      );
    });

    test('auditor (audit scope) suppresses the AI insight CTA', () async {
      final repo = MockDashboardRepository(simulatedLatency: Duration.zero);
      final result = await repo.loadSummary(
        _scope(DashboardScopeKind.audit, UserRole.auditor),
      );
      result.fold(
        (Failure _) => fail('expected Right'),
        (DashboardSummary s) {
          expect(s.aiInsight, isNull, reason: 'auditors are read-only');
          expect(s.todayStatus, isNotNull);
          expect(s.activeIncident, isNotNull);
        },
      );
    });
  });

  group('MockDashboardRepository.refreshSummary', () {
    test('returns a fresh snapshot whose KPIs differ from the prior load',
        () async {
      final repo = MockDashboardRepository(simulatedLatency: Duration.zero);
      final scope = _scope(DashboardScopeKind.national, UserRole.superAdmin);
      final first = (await repo.loadSummary(scope))
          .fold((Failure _) => null, (DashboardSummary s) => s);
      final second = (await repo.refreshSummary(scope))
          .fold((Failure _) => null, (DashboardSummary s) => s);
      expect(first, isNotNull);
      expect(second, isNotNull);
      // Variant nudges the meal counter; we expect movement.
      expect(
        second!.mealsDistributed!.today,
        isNot(equals(first!.mealsDistributed!.today)),
      );
    });
  });

  group('MockDashboardRepository guards', () {
    test('forbidden scope returns DashboardScopeForbiddenFailure', () async {
      final repo = MockDashboardRepository(
        simulatedLatency: Duration.zero,
        forbiddenScopes: const <DashboardScopeKind>{DashboardScopeKind.national},
      );
      final result = await repo.loadSummary(
        _scope(DashboardScopeKind.national, UserRole.parent),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (Failure f) => expect(f, isA<DashboardScopeForbiddenFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('missing projection returns DashboardProjectionMissingFailure',
        () async {
      final repo = MockDashboardRepository(
        simulatedLatency: Duration.zero,
        missingScopes: const <DashboardScopeKind>{DashboardScopeKind.region},
      );
      final result = await repo.loadSummary(
        _scope(DashboardScopeKind.region, UserRole.regionalAdmin),
      );
      result.fold(
        (Failure f) => expect(f, isA<DashboardProjectionMissingFailure>()),
        (_) => fail('expected Left'),
      );
    });
  });

  group('MockDashboardRepository.watchSummary', () {
    test('emits the first snapshot synchronously', () async {
      final repo = MockDashboardRepository(
        simulatedLatency: Duration.zero,
        tickInterval: const Duration(seconds: 60), // long, only first matters
      );
      final scope = _scope(DashboardScopeKind.national, UserRole.superAdmin);
      final first = await repo.watchSummary(scope).first;
      expect(first.isRight(), isTrue);
    });

    test('emits a guard failure as Left when the scope is forbidden',
        () async {
      final repo = MockDashboardRepository(
        simulatedLatency: Duration.zero,
        forbiddenScopes: const <DashboardScopeKind>{DashboardScopeKind.audit},
      );
      final scope = _scope(DashboardScopeKind.audit, UserRole.auditor);
      final first = await repo.watchSummary(scope).first;
      expect(first.isLeft(), isTrue);
    });
  });
}
