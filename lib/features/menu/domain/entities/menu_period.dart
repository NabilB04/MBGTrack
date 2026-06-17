// MBGTrack — MenuPeriod.
//
// The query window the user is browsing on the menu screens. The repository
// uses this to pick the right read pattern:
//
//   - daily   : load a single Menu by `dateOps`. Stream-listened so the UI
//               reflects approval workflow updates in real time.
//   - weekly  : load 7 consecutive Menus for the week containing
//               [referenceDate]. Week starts Monday (ISO).
//   - monthly : load every Menu whose `dateOps` falls inside the calendar
//               month containing [referenceDate].
//
// `referenceDate` is intentionally a `DateTime` (not just YYYY-MM-DD) so
// the controller can attach the user's timezone without ambiguity. The
// repository normalizes it to `dateOps` strings before hitting Firestore.

import 'package:equatable/equatable.dart';

enum MenuPeriodKind {
  daily,
  weekly,
  monthly;

  String get wire {
    switch (this) {
      case MenuPeriodKind.daily:
        return 'daily';
      case MenuPeriodKind.weekly:
        return 'weekly';
      case MenuPeriodKind.monthly:
        return 'monthly';
    }
  }

  static MenuPeriodKind? fromWire(String? wire) {
    if (wire == null) return null;
    for (final MenuPeriodKind k in MenuPeriodKind.values) {
      if (k.wire == wire) return k;
    }
    return null;
  }

  String get displayName {
    switch (this) {
      case MenuPeriodKind.daily:
        return 'Harian';
      case MenuPeriodKind.weekly:
        return 'Mingguan';
      case MenuPeriodKind.monthly:
        return 'Bulanan';
    }
  }
}

class MenuPeriod extends Equatable {
  const MenuPeriod({
    required this.kind,
    required this.referenceDate,
  });

  factory MenuPeriod.daily(DateTime date) =>
      MenuPeriod(kind: MenuPeriodKind.daily, referenceDate: _date(date));
  factory MenuPeriod.weekly(DateTime anyDayInWeek) =>
      MenuPeriod(kind: MenuPeriodKind.weekly, referenceDate: _date(anyDayInWeek));
  factory MenuPeriod.monthly(DateTime anyDayInMonth) => MenuPeriod(
        kind: MenuPeriodKind.monthly,
        referenceDate: _date(anyDayInMonth),
      );

  final MenuPeriodKind kind;

  /// A date that falls inside the desired window.
  final DateTime referenceDate;

  /// Inclusive start of the period as a `dateOps` string (YYYY-MM-DD).
  String get startDateOps {
    switch (kind) {
      case MenuPeriodKind.daily:
        return _format(referenceDate);
      case MenuPeriodKind.weekly:
        return _format(_startOfWeek(referenceDate));
      case MenuPeriodKind.monthly:
        return _format(DateTime(referenceDate.year, referenceDate.month));
    }
  }

  /// Inclusive end of the period as a `dateOps` string.
  String get endDateOps {
    switch (kind) {
      case MenuPeriodKind.daily:
        return _format(referenceDate);
      case MenuPeriodKind.weekly:
        return _format(_startOfWeek(referenceDate).add(const Duration(days: 6)));
      case MenuPeriodKind.monthly:
        final firstNext = (referenceDate.month == 12)
            ? DateTime(referenceDate.year + 1)
            : DateTime(referenceDate.year, referenceDate.month + 1);
        return _format(firstNext.subtract(const Duration(days: 1)));
    }
  }

  /// Human label for headers ("Senin, 8 Juni 2026" / "8–14 Jun" / "Juni 2026").
  String get displayLabel {
    switch (kind) {
      case MenuPeriodKind.daily:
        return _displayDay(referenceDate);
      case MenuPeriodKind.weekly:
        final start = _startOfWeek(referenceDate);
        final end = start.add(const Duration(days: 6));
        return '${_displayShortDay(start)} – ${_displayShortDay(end)}';
      case MenuPeriodKind.monthly:
        return '${_idMonths[referenceDate.month - 1]} ${referenceDate.year}';
    }
  }

  static DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _startOfWeek(DateTime d) {
    // ISO week starts Monday (weekday == 1).
    final wd = d.weekday;
    return DateTime(d.year, d.month, d.day).subtract(Duration(days: wd - 1));
  }

  static String _format(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String _displayDay(DateTime d) {
    return '${_idDays[d.weekday - 1]}, ${d.day} ${_idMonths[d.month - 1]} ${d.year}';
  }

  static String _displayShortDay(DateTime d) =>
      '${d.day} ${_idMonthsShort[d.month - 1]}';

  static const List<String> _idDays = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _idMonths = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _idMonthsShort = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  List<Object?> get props => <Object?>[kind, referenceDate];
}
