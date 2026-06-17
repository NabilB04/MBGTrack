// MBGTrack — RoleHome navigation policy tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/auth/presentation/role_home.dart';

void main() {
  group('RoleHome.pathFor', () {
    test('every role lands on the protected /home shell in Phase 2', () {
      for (final role in UserRole.values) {
        expect(RoleHome.pathFor(role), AppRoutes.home, reason: role.wire);
      }
    });
  });

  group('RoleHome.isAllowed', () {
    test('parents cannot reach reports or distribution', () {
      expect(RoleHome.isAllowed(UserRole.parent, AppRoutes.reports), isFalse);
      expect(
        RoleHome.isAllowed(UserRole.parent, AppRoutes.distribution),
        isFalse,
      );
    });

    test('kitchen staff may reach cooking but not procurement', () {
      expect(
        RoleHome.isAllowed(UserRole.kitchenStaff, AppRoutes.cooking),
        isTrue,
      );
      expect(
        RoleHome.isAllowed(UserRole.kitchenStaff, AppRoutes.procurement),
        isFalse,
      );
    });

    test('logistics may reach trip detail under /distribution', () {
      expect(
        RoleHome.isAllowed(
          UserRole.logistics,
          '/distribution/trip/abc-123',
        ),
        isTrue,
      );
    });

    test('super admin reaches every top-level surface', () {
      const surfaces = <String>[
        AppRoutes.home,
        AppRoutes.menu,
        AppRoutes.procurement,
        AppRoutes.cooking,
        AppRoutes.distribution,
        AppRoutes.school,
        AppRoutes.reports,
        AppRoutes.settings,
        AppRoutes.sync,
      ];
      for (final s in surfaces) {
        expect(RoleHome.isAllowed(UserRole.superAdmin, s), isTrue, reason: s);
      }
    });

    test('vendor may not reach the cooking surface', () {
      expect(
        RoleHome.isAllowed(UserRole.vendor, AppRoutes.cooking),
        isFalse,
      );
    });
  });
}
