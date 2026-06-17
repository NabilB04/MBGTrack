// MBGTrack — MenuPlanHeader.
//
// Header strip used by the weekly and monthly screens. Renders the
// period's headline indicator chip, the green/yellow/red split, the
// average macros, and a coverage line ("X dari Y hari memiliki menu").

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_indicator_chip.dart';

class MenuPlanHeader extends StatelessWidget {
  const MenuPlanHeader({required this.plan, super.key});

  final MenuPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = plan.summary;
    final indicator = s.headlineIndicator;
    final palette = akgPalette(indicator);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: palette.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  plan.period.displayLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              AkgIndicatorChip(
                indicator: indicator,
                score: s.avgScore,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _IndicatorSplit(
            green: s.greenCount,
            yellow: s.yellowCount,
            red: s.redCount,
          ),
          const SizedBox(height: AppSpacing.md),
          _AvgRow(plan: plan),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              const Icon(
                Icons.calendar_month_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${s.daysWithMenu} dari ${s.daysCovered} hari memiliki menu '
                '(${s.coveragePct.toStringAsFixed(0)}% cakupan)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IndicatorSplit extends StatelessWidget {
  const _IndicatorSplit({
    required this.green,
    required this.yellow,
    required this.red,
  });
  final int green;
  final int yellow;
  final int red;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget cell(String label, int count, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            children: <Widget>[
              Text(
                '$count',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: <Widget>[
        cell('Memenuhi', green, AppColors.success),
        const SizedBox(width: AppSpacing.sm),
        cell('Tinjau', yellow, AppColors.warning),
        const SizedBox(width: AppSpacing.sm),
        cell('Belum', red, AppColors.danger),
      ],
    );
  }
}

class _AvgRow extends StatelessWidget {
  const _AvgRow({required this.plan});
  final MenuPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = plan.summary;
    Widget cell(String label, String value) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: <Widget>[
        cell('Rerata kalori', '${s.avgKcal.toStringAsFixed(0)} kkal'),
        cell('Protein', '${s.avgProteinG.toStringAsFixed(1)} g'),
        cell('Lemak', '${s.avgFatG.toStringAsFixed(1)} g'),
        cell('Karbo', '${s.avgCarbohydrateG.toStringAsFixed(1)} g'),
      ],
    );
  }
}
