// MBGTrack — MenuWeeklyView.
//
// Lays out a Mon-Sun grid (7 cells) for the week containing the
// reference date. Cells without a published menu render an empty
// placeholder so gaps are honest. Tapping a cell opens the menu detail
// page; tapping the prev/next arrows shifts the reference by 7 days.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_plan_header.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_week_tile.dart';

class MenuWeeklyView extends StatelessWidget {
  const MenuWeeklyView({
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
    final week = _resolveWeek(plan);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        _WeekSwitcher(
          reference: plan.period.referenceDate,
          onChange: onChangeReference,
        ),
        const SizedBox(height: AppSpacing.md),
        MenuPlanHeader(plan: plan),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= AppBreakpoints.tablet;
            final crossAxisCount = isWide ? 7 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: isWide ? 0.75 : 1.05,
              ),
              itemCount: 7,
              itemBuilder: (BuildContext context, int index) {
                final day = week[index];
                if (day.menu == null) {
                  return MenuWeekTileEmpty(
                    weekdayLabel: day.weekdayLabel,
                    dayNumber: day.date.day,
                  );
                }
                return MenuWeekTile(
                  menu: day.menu!,
                  weekdayLabel: day.weekdayLabel,
                  dayNumber: day.date.day,
                  onTap: () => onOpenMenu(day.menu!.id),
                );
              },
            );
          },
        ),
      ],
    );
  }

  List<_WeekDay> _resolveWeek(MenuPlan plan) {
    // Map the plan's menus by `dateOps` for O(1) lookup.
    final byDate = <String, Menu>{};
    for (final m in plan.menus) {
      byDate[m.dateOps] = m;
    }

    // Walk Mon..Sun starting from the period's start.
    final start = _parseDateOps(plan.period.startDateOps);
    return List<_WeekDay>.generate(7, (int i) {
      final date = start.add(Duration(days: i));
      final ops = _formatDateOps(date);
      return _WeekDay(
        date: date,
        weekdayLabel: _weekdayLabel(date),
        menu: byDate[ops],
      );
    });
  }

  String _weekdayLabel(DateTime d) {
    const labels = <String>['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return labels[d.weekday - 1];
  }

  String _formatDateOps(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  DateTime _parseDateOps(String s) {
    final parts = s.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}

class _WeekDay {
  const _WeekDay({
    required this.date,
    required this.weekdayLabel,
    required this.menu,
  });
  final DateTime date;
  final String weekdayLabel;
  final Menu? menu;
}

class _WeekSwitcher extends StatelessWidget {
  const _WeekSwitcher({required this.reference, required this.onChange});
  final DateTime reference;
  final ValueChanged<DateTime> onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: 'Pekan sebelumnya',
          icon: const Icon(Icons.chevron_left),
          onPressed: () =>
              onChange(reference.subtract(const Duration(days: 7))),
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
          tooltip: 'Pekan berikutnya',
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onChange(reference.add(const Duration(days: 7))),
        ),
      ],
    );
  }

  String _label(DateTime d) {
    final wd = d.weekday;
    final monday = DateTime(d.year, d.month, d.day)
        .subtract(Duration(days: wd - 1));
    final sunday = monday.add(const Duration(days: 6));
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
    if (monday.month == sunday.month) {
      return '${monday.day} – ${sunday.day} ${months[monday.month - 1]} ${monday.year}';
    }
    return '${monday.day} ${months[monday.month - 1]} – ${sunday.day} ${months[sunday.month - 1]} ${monday.year}';
  }
}
