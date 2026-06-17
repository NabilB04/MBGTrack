// MBGTrack — SchoolsMonitoredCard.
//
// Coverage-first card: how many schools the active scope is tracking,
// served vs. pending vs. blocked, and the served-coverage percentage as
// a circular gauge. Surfaces the anomaly-center bottleneck (architecture
// §6.10) without dropping into the dedicated incidents page.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/schools_monitored.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/dashboard_card.dart';

class SchoolsMonitoredCard extends StatelessWidget {
  const SchoolsMonitoredCard({super.key, required this.data, this.onTap});

  final SchoolsMonitored data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final coverage = (data.coveragePct / 100).clamp(0.0, 1.0);
    final coverageColor = coverage >= 0.95
        ? AppColors.success
        : coverage >= 0.85
            ? AppColors.warning
            : AppColors.danger;

    return DashboardCard(
      title: 'Sekolah Termonitor',
      subtitle:
          '${_fmt(data.servedToday)} dari ${_fmt(data.totalSchools)} sekolah',
      leading: const Icon(Icons.school_outlined, color: AppColors.info, size: 22),
      onTap: onTap,
      semanticLabel:
          'Cakupan ${data.coveragePct.toStringAsFixed(1)} persen dari ${data.totalSchools} sekolah.',
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 96,
            height: 96,
            child: _CoverageGauge(
              value: coverage,
              color: coverageColor,
              label: '${data.coveragePct.toStringAsFixed(1)}%',
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _StatusRow(
                  color: AppColors.success,
                  label: 'Terlayani',
                  value: _fmt(data.servedToday),
                ),
                const SizedBox(height: AppSpacing.sm),
                _StatusRow(
                  color: AppColors.warning,
                  label: 'Menunggu',
                  value: _fmt(data.pendingToday),
                ),
                const SizedBox(height: AppSpacing.sm),
                _StatusRow(
                  color: AppColors.danger,
                  label: 'Terblokir',
                  value: _fmt(data.blockedToday),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverageGauge extends StatelessWidget {
  const _CoverageGauge({
    required this.value,
    required this.color,
    required this.label,
  });
  final double value;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        SizedBox(
          width: 96,
          height: 96,
          child: CircularProgressIndicator(
            value: value,
            strokeWidth: 8,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
        Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.color,
    required this.label,
    required this.value,
  });
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

String _fmt(int v) {
  final s = v.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    if (i > 0 && fromEnd % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}
