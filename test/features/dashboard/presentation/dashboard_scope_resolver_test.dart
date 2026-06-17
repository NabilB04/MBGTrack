// MBGTrack — Tests for resolveDashboardScope.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/auth/domain/entities/auth_method.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/presentation/scope/dashboard_scope_resolver.dart';

AuthSession _session({required UserRole role, required String orgPath}) {
  final assignment = RoleAssignment(
    id: 'a1',
    userId: 'u1',
    role: role,
    orgUnitId: 'unit-1',
    orgPath: orgPath,
    validFrom: DateTime(2026, 1, 1),
  );
  final user = AuthUser(
    id: 'u1',
    displayName: 'Test',
    status: UserStatus.active,
    assignments: <RoleAssignment>[assignment],
    activeAssignment: assignment,
  );
  return AuthSession(
    user: user,
    method: AuthMethod.emailPassword,
    issuedAt: DateTime(2026, 1, 1),
    tokenExpiresAt: DateTime(2026, 1, 2),
  );
}

void main() {
  group('resolveDashboardScope', () {
    test('superAdmin -> national with root orgPath', () {
      final scope = resolveDashboardScope(
        _session(role: UserRole.superAdmin, orgPath: '/'),
      );
      expect(scope.kind, DashboardScopeKind.national);
      expect(scope.orgPath, '/');
    });

    test('regionalAdmin -> region with the session orgPath', () {
      final scope = resolveDashboardScope(
        _session(role: UserRole.regionalAdmin, orgPath: '/ID/JB'),
      );
      expect(scope.kind, DashboardScopeKind.region);
      expect(scope.orgPath, '/ID/JB');
      expect(scope.orgUnitId, 'unit-1');
    });

    test('sppgManager / nutritionist / kitchenStaff / logistics / vendor '
        '-> sppg', () {
      const sppgRoles = <UserRole>{
        UserRole.sppgManager,
        UserRole.nutritionist,
        UserRole.kitchenStaff,
        UserRole.logistics,
        UserRole.vendor,
      };
      for (final role in sppgRoles) {
        final scope = resolveDashboardScope(
          _session(role: role, orgPath: '/ID/JB/BDG/SPPG-001'),
        );
        expect(scope.kind, DashboardScopeKind.sppg, reason: role.toString());
      }
    });

    test('schoolCoordinator -> school', () {
      final scope = resolveDashboardScope(
        _session(role: UserRole.schoolCoordinator, orgPath: '/ID/JB/BDG/SCH-7'),
      );
      expect(scope.kind, DashboardScopeKind.school);
    });

    test('parent -> beneficiary (beneficiaryId is null in Phase 3)', () {
      final scope = resolveDashboardScope(
        _session(role: UserRole.parent, orgPath: '/ID/JB/BDG/SCH-7'),
      );
      expect(scope.kind, DashboardScopeKind.beneficiary);
      expect(scope.beneficiaryId, isNull);
    });

    test('auditor -> audit, defaults orgPath to / when empty', () {
      final scope = resolveDashboardScope(
        _session(role: UserRole.auditor, orgPath: ''),
      );
      expect(scope.kind, DashboardScopeKind.audit);
      expect(scope.orgPath, '/');
    });
  });
}
