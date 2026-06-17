// MBGTrack — Menu scope resolver tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/auth/domain/entities/auth_method.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/menu/presentation/scope/menu_scope_resolver.dart';

void main() {
  AuthSession sessionFor({
    required UserRole role,
    String orgPath = '/ID/JB/BDG/SPPG-001',
    String orgUnitId = 'org-sppg-001',
  }) {
    final assignment = RoleAssignment(
      id: 'role-1',
      userId: 'user-1',
      role: role,
      orgUnitId: orgUnitId,
      orgPath: orgPath,
      validFrom: DateTime(2026),
    );
    final user = AuthUser(
      id: 'user-1',
      displayName: 'Tester',
      status: UserStatus.active,
      assignments: <RoleAssignment>[assignment],
      activeAssignment: assignment,
    );
    return AuthSession(
      user: user,
      method: AuthMethod.phoneOtp,
      issuedAt: DateTime(2026),
      tokenExpiresAt: DateTime(2026, 6).add(const Duration(hours: 1)),
    );
  }

  group('resolveMenuScope', () {
    test('superAdmin gets the root orgPath', () {
      final scope = resolveMenuScope(sessionFor(
        role: UserRole.superAdmin,
        orgPath: '/',
      ));
      expect(scope.orgPath, '/');
      expect(scope.role, UserRole.superAdmin);
      expect(scope.sppgId, isNull);
      expect(scope.canEdit, isFalse);
    });

    test('regionalAdmin keeps the session orgPath, no sppgId', () {
      final scope = resolveMenuScope(sessionFor(
        role: UserRole.regionalAdmin,
        orgPath: '/ID/JB',
      ));
      expect(scope.orgPath, '/ID/JB');
      expect(scope.sppgId, isNull);
    });

    test('SPPG roles attach sppgId from the active assignment', () {
      for (final role in <UserRole>[
        UserRole.sppgManager,
        UserRole.nutritionist,
        UserRole.kitchenStaff,
        UserRole.logistics,
        UserRole.vendor,
      ]) {
        final scope = resolveMenuScope(sessionFor(role: role));
        expect(scope.role, role);
        expect(scope.sppgId, 'org-sppg-001');
      }
    });

    test('only sppgManager + nutritionist may edit', () {
      expect(
        resolveMenuScope(sessionFor(role: UserRole.sppgManager)).canEdit,
        isTrue,
      );
      expect(
        resolveMenuScope(sessionFor(role: UserRole.nutritionist)).canEdit,
        isTrue,
      );
      expect(
        resolveMenuScope(sessionFor(role: UserRole.kitchenStaff)).canEdit,
        isFalse,
      );
      expect(
        resolveMenuScope(sessionFor(role: UserRole.vendor)).canEdit,
        isFalse,
      );
    });

    test('schoolCoordinator carries schoolId not sppgId', () {
      final scope = resolveMenuScope(sessionFor(
        role: UserRole.schoolCoordinator,
        orgUnitId: 'school-77',
      ));
      expect(scope.schoolId, 'school-77');
      expect(scope.sppgId, isNull);
    });

    test('parent is bounded by orgPath only', () {
      final scope = resolveMenuScope(sessionFor(
        role: UserRole.parent,
        orgPath: '/ID/JB',
      ));
      expect(scope.role, UserRole.parent);
      expect(scope.sppgId, isNull);
      expect(scope.schoolId, isNull);
    });

    test('auditor is read-only at orgPath', () {
      final scope = resolveMenuScope(sessionFor(
        role: UserRole.auditor,
        orgPath: '/',
      ));
      expect(scope.role, UserRole.auditor);
      expect(scope.canEdit, isFalse);
    });
  });
}
