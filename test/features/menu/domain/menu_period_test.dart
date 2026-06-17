// MBGTrack — MenuPeriod tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';

void main() {
  group('MenuPeriod', () {
    test('daily window is a single day', () {
      final p = MenuPeriod.daily(DateTime(2026, 6, 8));
      expect(p.startDateOps, '2026-06-08');
      expect(p.endDateOps, '2026-06-08');
    });

    test('weekly window is Mon..Sun ISO inclusive', () {
      // 2026-06-10 is a Wednesday. The week should span Mon 8th → Sun 14th.
      final p = MenuPeriod.weekly(DateTime(2026, 6, 10));
      expect(p.startDateOps, '2026-06-08');
      expect(p.endDateOps, '2026-06-14');
    });

    test('weekly window honors a Sunday reference', () {
      // Sunday 2026-06-14 should still resolve to its containing week.
      final p = MenuPeriod.weekly(DateTime(2026, 6, 14));
      expect(p.startDateOps, '2026-06-08');
      expect(p.endDateOps, '2026-06-14');
    });

    test('monthly window covers the calendar month', () {
      final p = MenuPeriod.monthly(DateTime(2026, 6, 23));
      expect(p.startDateOps, '2026-06-01');
      expect(p.endDateOps, '2026-06-30');
    });

    test('monthly window handles December (year rollover)', () {
      final p = MenuPeriod.monthly(DateTime(2026, 12, 5));
      expect(p.startDateOps, '2026-12-01');
      expect(p.endDateOps, '2026-12-31');
    });

    test('display label for monthly is human-readable', () {
      final p = MenuPeriod.monthly(DateTime(2026, 6));
      expect(p.displayLabel, 'Juni 2026');
    });

    test('kind round-trips through wire', () {
      for (final kind in MenuPeriodKind.values) {
        expect(MenuPeriodKind.fromWire(kind.wire), kind);
      }
    });
  });
}
