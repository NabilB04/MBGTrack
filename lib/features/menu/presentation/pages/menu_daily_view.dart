// MBGTrack — MenuDailyView.
//
// Renders today's menu (or the menu for whichever date the user has
// navigated to). The plan is expected to carry exactly one menu when
// the period is daily; if the day has no plan we render an empty cell
// with a friendly call-to-action.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_compliance_breakdown.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_day_card.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_item_tile.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/nutrition_panel.dart';

class MenuDailyView extends StatelessWidget {
  const MenuDailyView({
    required this.plan,
    required this.onChangeDate,
    super.key,
  });

  final MenuPlan plan;
  final ValueChanged<DateTime> onChangeDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final menu = plan.menus.isEmpty ? null : plan.menus.first;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        _DateSwitcher(
          reference: plan.period.referenceDate,
          onChange: onChangeDate,
        ),
        const SizedBox(height: AppSpacing.md),
        if (menu == null) const _EmptyDay() else _DayContent(menu: menu),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Text(
            'Diperbarui ${_formatTime(plan.refreshedAt)}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class _DateSwitcher extends StatelessWidget {
  const _DateSwitcher({required this.reference, required this.onChange});
  final DateTime reference;
  final ValueChanged<DateTime> onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: 'Hari sebelumnya',
          icon: const Icon(Icons.chevron_left),
          onPressed: () =>
              onChange(reference.subtract(const Duration(days: 1))),
        ),
        Expanded(
          child: Center(
            child: Text(
              _displayDay(reference),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Hari berikutnya',
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onChange(reference.add(const Duration(days: 1))),
        ),
      ],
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
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay();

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
            Icons.no_meals_outlined,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Belum ada menu untuk hari ini',
            style: theme.textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Cek kembali nanti atau hubungi koordinator SPPG.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _DayContent extends StatelessWidget {
  const _DayContent({required this.menu});
  final Menu menu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MenuDayCard(
          menu: menu,
          onTap: () => context.goNamed(
            AppRouteNames.menuDetail,
            pathParameters: <String, String>{'id': menu.id},
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Komposisi gizi',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        NutritionPanel(profile: menu.totalNutrition),
        const SizedBox(height: AppSpacing.lg),
        for (final slot in menu.meals) ...<Widget>[
          Text(
            slot.kind.displayName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (int i = 0; i < slot.items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            MenuItemTile(item: slot.items[i]),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
        AkgComplianceBreakdown(evaluation: menu.akg),
      ],
    );
  }
}
