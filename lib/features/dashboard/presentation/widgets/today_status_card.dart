// MBGTrack — TodayStatusCard.
//
// Cooks-up snapshot of today's distribution health for the active scope:
// status pill (onTrack / attention / critical / idle), a one-line headline,
// distribution + consumption progress bars, and the planned/delivered/
// consumed counters. Lives at the top of the home stack because operational
// reaction time matters most (architecture §6.10).

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/today_status.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/dashboard_card.dart';

class TodayStatusCard extends StatelessWidget {
  const TodayStatusCard({super.key, required this.status, this.onTap});

  final TodayStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = _toneFor(status.level);

    return DashboardCard(
      title: 'Status MBG Hari Ini',
      subtitle: status.dateOps,
      leading: Icon(_iconFor(status.level), color: tone.color, size: 22),
      trailing: DashboardChip(
        label: tone.label,
        icon: tone.icon,
        color: tone.color,
      ),
      accentColor: tone.color,
      onTap: onTap,
      semanticLabel:
          'Status hari ini ${tone.label}. ${status.headline}. '
          'Terkirim ${status.deliveredMeals} dari ${status.plannedMeals} porsi.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            status.headline,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _ProgressRow(
            label: 'Distribusi',
            valueLabel:
                '${_fmt(status.deliveredMeals)} / ${_fmt(status.plannedMeals)}',
            progress: status.distributionProgress,
            color: tone.color,
          ),
          const SizedBox(height: AppSpacing.md),
          _ProgressRow(
            label: 'Konsumsi',
            valueLabel:
                '${_fmt(status.consumedMeals)} / ${_fmt(status.deliveredMeals)}',
            progress: status.consumptionProgress,
            color: AppColors.info,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: _MetricTile(
                  label: 'Batch aktif',
                  value: _fmt(status.activeBatches),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _MetricTile(
                  label: 'Selesai',
                  value: _fmt(status.completedBatches),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToneStyle {
  const _ToneStyle({required this.label, required this.icon, required this.color});
  final String label;
  final IconData icon;
  final Color color;
}

_ToneStyle _toneFor(TodayStatusLevel level) {
  switch (level) {
    case TodayStatusLevel.onTrack:
      return const _ToneStyle(
        label: 'On track',
        icon: Icons.check_circle_outline,
        color: AppColors.success,
      );
    case TodayStatusLevel.attention:
      return const _ToneStyle(
        label: 'Perhatian',
        icon: Icons.error_outline,
        color: AppColors.warning,
      );
    case TodayStatusLevel.critical:
      return const _ToneStyle(
        label: 'Kritis',
        icon: Icons.warning_amber_rounded,
        color: AppColors.danger,
      );
    case TodayStatusLevel.idle:
      return const _ToneStyle(
        label: 'Belum aktif',
        icon: Icons.schedule,
        color: AppColors.textMuted,
      );
  }
}

IconData _iconFor(TodayStatusLevel level) => _toneFor(level).icon;

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.valueLabel,
    required this.progress,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(label, style: theme.textTheme.labelLarge),
            Text(
              valueLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 6,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

String _fmt(int v) {
  // Lightweight thousands grouping using a dot, matching Indonesian convention.
  final s = v.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    if (i > 0 && fromEnd % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}
