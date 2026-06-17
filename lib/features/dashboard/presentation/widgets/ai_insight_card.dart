// MBGTrack — AiInsightCard.
//
// AI-generated narrative card. Renders the model's title + body, a
// confidence indicator, and an optional CTA wired to a go_router named
// route. Tone drives the chip color so a "warning" insight reads
// differently from a "positive" one without changing the layout.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/ai_insight.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/dashboard_card.dart';

class AiInsightCard extends StatelessWidget {
  const AiInsightCard({
    super.key,
    required this.insight,
    this.onTap,
    this.onAction,
  });

  final AiInsight insight;
  final VoidCallback? onTap;

  /// Invoked when the user taps the CTA. Passed the (named) route so the
  /// host page can decide whether to push, replace, or ignore.
  final void Function(String route)? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = _toneFor(insight.tone);
    final showLowConfidenceHint = insight.confidence < 0.6;

    return DashboardCard(
      title: 'Wawasan AI',
      subtitle:
          '${_categoryLabel(insight.category)} • ${insight.modelVersion}',
      leading: Icon(Icons.auto_awesome, color: tone.color, size: 22),
      trailing: DashboardChip(
        label: tone.label,
        color: tone.color,
      ),
      accentColor: tone.color,
      onTap: onTap,
      semanticLabel: 'Wawasan AI: ${insight.title}.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            insight.title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            insight.body,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Icon(
                Icons.verified_outlined,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Keyakinan ${(insight.confidence * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (showLowConfidenceHint) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '• Tinjau',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Spacer(),
              if (insight.callToAction != null &&
                  insight.callToActionRoute != null)
                TextButton.icon(
                  onPressed: () => onAction?.call(insight.callToActionRoute!),
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: Text(insight.callToAction!),
                  style: TextButton.styleFrom(
                    foregroundColor: tone.color,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    minimumSize: const Size(0, 32),
                  ),
                ),
            ],
          ),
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

_Tone _toneFor(InsightTone tone) {
  switch (tone) {
    case InsightTone.positive:
      return const _Tone(label: 'Positif', color: AppColors.success);
    case InsightTone.neutral:
      return const _Tone(label: 'Netral', color: AppColors.info);
    case InsightTone.warning:
      return const _Tone(label: 'Perhatian', color: AppColors.warning);
    case InsightTone.critical:
      return const _Tone(label: 'Kritis', color: AppColors.danger);
  }
}

String _categoryLabel(InsightCategory category) {
  switch (category) {
    case InsightCategory.nutrition:
      return 'Gizi';
    case InsightCategory.distribution:
      return 'Distribusi';
    case InsightCategory.cost:
      return 'Biaya';
    case InsightCategory.fraud:
      return 'Anomali';
    case InsightCategory.forecast:
      return 'Prediksi';
    case InsightCategory.other:
      return 'Lainnya';
  }
}
