// MBGTrack — MenuMonthlyView.
//
// Renders the calendar month containing the reference date as a
// scrollable list of MenuDayCards (one per day with a published menu)
// preceded by the period header. Days without menus are reported in the
// header coverage line; we don't render empty rows in the body to keep
// the list scannable on phones.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_day_card.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_plan_header.dart';

class MenuMonthlyView extends StatelessWidget {
  const MenuMonthlyView({
    required this.plan,
    required this.onChangeReference,
    required this.onOpenMenu,
    super.key,
  });

  final MenuPlan plan;
  final ValueChanged<DateTime> onChangeReference;
  final ValueChanged<String> onOpenMenu;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        _MonthSwitcher(
          reference: plan.period.referenceDate,
          onChange: onChangeReference,
        ),
        const SizedBox(height: AppSpacing.md),
        MenuPlanHeader(plan: plan),
        const SizedBox(height: AppSpacing.lg),
        if (plan.menus.isEmpty)
          const _EmptyMonth()
        else
          for (int i = 0; i < plan.menus.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            MenuDayCard(
              menu: plan.menus[i],
              dateLabel: _displayDay(_dateFor(plan.menus[i])),
              onTap: () => onOpenMenu(plan.menus[i].id),
            ),
          ],
      ],
    );
  }

  DateTime _dateFor(Menu menu) {
    final parts = menu.dateOps.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  String _displayDay(DateTime d) {
    const days = <String>[
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = <String>[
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
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
  }
}

class _EmptyMonth extends StatelessWidget {
  const _EmptyMonth();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.calendar_today_outlined,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Belum ada menu pada bulan ini',
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher({required this.reference, required this.onChange});
  final DateTime reference;
  final ValueChanged<DateTime> onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: 'Bulan sebelumnya',
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onChange(_addMonths(reference, -1)),
        ),
        Expanded(
          child: Center(
            child: Text(
              _label(reference),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Bulan berikutnya',
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onChange(_addMonths(reference, 1)),
        ),
      ],
    );
  }

  DateTime _addMonths(DateTime d, int delta) {
    final m = d.month + delta;
    var y = d.year + (m - 1) ~/ 12;
    var month = ((m - 1) % 12) + 1;
    if (month <= 0) {
      month += 12;
      y -= 1;
    }
    final lastDayOfTarget = DateTime(y, month + 1, 0).day;
    final day = d.day > lastDayOfTarget ? lastDayOfTarget : d.day;
    return DateTime(y, month, day);
  }

  String _label(DateTime d) {
    const months = <String>[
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
    return '${months[d.month - 1]} ${d.year}';
  }
}
