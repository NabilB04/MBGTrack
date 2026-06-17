// MBGTrack — RoleAssignment validity tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

void main() {
  RoleAssignment buildAssignment({
    required DateTime validFrom,
    DateTime? validTo,
  }) {
    return RoleAssignment(
      id: 'r1',
      userId: 'u1',
      role: UserRole.sppgManager,
      orgUnitId: 'sppg-001',
      orgPath: '/ID/JB/BDG/SPPG-001',
      validFrom: validFrom,
      validTo: validTo,
    );
  }

  group('RoleAssignment.isActiveAt', () {
    final now = DateTime.utc(2026, 1, 1, 12);

    test('inside the validity window', () {
      final a = buildAssignment(
        validFrom: now.subtract(const Duration(days: 1)),
        validTo: now.add(const Duration(days: 1)),
      );
      expect(a.isActiveAt(now), isTrue);
    });

    test('before validFrom', () {
      final a = buildAssignment(validFrom: now.add(const Duration(hours: 1)));
      expect(a.isActiveAt(now), isFalse);
    });

    test('after validTo', () {
      final a = buildAssignment(
        validFrom: now.subtract(const Duration(days: 30)),
        validTo: now.subtract(const Duration(seconds: 1)),
      );
      expect(a.isActiveAt(now), isFalse);
    });

    test('open-ended (no validTo)', () {
      final a = buildAssignment(
        validFrom: now.subtract(const Duration(days: 365)),
      );
      expect(a.isActiveAt(now), isTrue);
    });
  });
}
