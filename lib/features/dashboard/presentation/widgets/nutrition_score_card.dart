// MBGTrack — NutritionScoreCard.
//
// Composite AKG (Angka Kecukupan Gizi) score with grade pill and a
// breakdown of the five tracked adequacy dimensions (kcal, protein, iron,
// calcium, vitamin A). Numbers come from the daily roll-up; Phase 4 wires
// the AI scanner output into the same projection.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/nutrition_score.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/dashboard_card.dart';

class NutritionScoreCard extends StatelessWidget {
  const NutritionScoreCard({super.key, required this.score, this.onTap});

  final NutritionScore score;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = _gradeTone(score.grade);
    final delta = score.deltaVsLastWeekPct;
    final deltaUp = delta >= 0;

    return DashboardCard(
      title: 'Skor Gizi',
      subtitle: '${_fmt(score.sampledScans)} pemindaian dianalisis',
      leading: const Icon(Icons.health_and_safety_outlined,
          color: AppColors.success, size: 22),
      trailing: DashboardChip(
        label: tone.label,
        color: tone.color,
      ),
      onTap: onTap,
      semanticLabel:
          'Skor gizi ${score.score.toStringAsFixed(1)} dari 100, kategori ${tone.label}.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                score.score.toStringAsFixed(1),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '/ 100',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                deltaUp ? Icons.trending_up : Icons.trending_down,
                size: 18,
                color: deltaUp ? AppColors.success : AppColors.danger,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                '${deltaUp ? '+' : ''}${delta.toStringAsFixed(1)}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: deltaUp ? AppColors.success : AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _Bar(label: 'Energi (kcal)', valuePct: score.kcalAdequacyPct),
          const SizedBox(height: AppSpacing.sm),
          _Bar(label: 'Protein', valuePct: score.proteinAdequacyPct),
          const SizedBox(height: AppSpacing.sm),
          _Bar(label: 'Zat besi', valuePct: score.ironAdequacyPct),
          const SizedBox(height: AppSpacing.sm),
          _Bar(label: 'Kalsium', valuePct: score.calciumAdequacyPct),
          const SizedBox(height: AppSpacing.sm),
          _Bar(label: 'Vitamin A', valuePct: score.vitaminAAdequacyPct),
        ],
      ),
    );
  }
}

class _Tone {
  const _Tone({required this.label, required this.color});
  final String label;
  final Color color;
}

_Tone _gradeTone(NutritionGrade grade) {
  switch (grade) {
    case NutritionGrade.excellent:
      return const _Tone(label: 'Sangat baik', color: AppColors.success);
    case NutritionGrade.good:
      return const _Tone(label: 'Baik', color: AppColors.success);
    case NutritionGrade.fair:
      return const _Tone(label: 'Cukup', color: AppColors.warning);
    case NutritionGrade.poor:
      return const _Tone(label: 'Kurang', color: AppColors.danger);
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.valuePct});
  final String label;
  final double valuePct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (valuePct / 100).clamp(0.0, 1.0);
    final color = valuePct >= 90
        ? AppColors.success
        : valuePct >= 75
            ? AppColors.warning
            : AppColors.danger;
    return Row(
      children: <Widget>[
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              backgroundColor: color.withValues(alpha: 0.12),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 44,
          child: Text(
            '${valuePct.toStringAsFixed(0)}%',
            textAlign: TextAlign.right,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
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
