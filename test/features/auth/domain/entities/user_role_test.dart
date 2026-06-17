// MBGTrack — UserRole wire format tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

void main() {
  group('UserRole.fromWire', () {
    test('round-trips every canonical value', () {
      for (final role in UserRole.values) {
        expect(UserRole.fromWire(role.wire), role);
      }
    });

    test('returns null for unknown wires', () {
      expect(UserRole.fromWire('something_made_up'), isNull);
      expect(UserRole.fromWire(''), isNull);
      expect(UserRole.fromWire(null), isNull);
    });
  });

  group('UserRole.requiresOrgScope', () {
    test('super admin and auditor are unscoped', () {
      expect(UserRole.superAdmin.requiresOrgScope, isFalse);
      expect(UserRole.auditor.requiresOrgScope, isFalse);
    });

    test('every other role requires an orgPath', () {
      for (final role in UserRole.values) {
        if (role == UserRole.superAdmin || role == UserRole.auditor) continue;
        expect(role.requiresOrgScope, isTrue, reason: role.wire);
      }
    });
  });

  test('only auditor is read-only', () {
    for (final role in UserRole.values) {
      expect(role.isReadOnly, role == UserRole.auditor, reason: role.wire);
    }
  });
}
