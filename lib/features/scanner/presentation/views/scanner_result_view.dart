// MBGTrack — ScannerResultView.
//
// Terminal stage of a successful scan. Renders:
//   - the four-band [`ScanScoreBadge`](../widgets/scan_score_badge.dart:1),
//   - the headline numeric value + adequacy bars per macro,
//   - the per-classification list with confidence + portion + nutrition,
//   - any anomalies as a warning strip,
//   - "scan again" + "back to home" CTAs.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/macro_tile.dart';
import 'package:mbgtrack/features/scanner/domain/entities/food_classification.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_score.dart';
import 'package:mbgtrack/features/scanner/presentation/controllers/scan_controller.dart';
import 'package:mbgtrack/features/scanner/presentation/widgets/scan_score_badge.dart';

class ScannerResultView extends ConsumerWidget {
  const ScannerResultView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scanControllerProvider);
    final result = state.result;
    if (result == null) {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.surface,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          _Header(result: result),
          const SizedBox(height: AppSpacing.lg),
          _MacroBars(score: result.score),
          const SizedBox(height: AppSpacing.lg),
          _TotalsCard(result: result),
          const SizedBox(height: AppSpacing.lg),
          if (result.anomalies.isNotEmpty) ...<Widget>[
            _AnomaliesCard(anomalies: result.anomalies),
            const SizedBox(height: AppSpacing.lg),
          ],
          _ClassificationsList(classifications: result.classifications),
          const SizedBox(height: AppSpacing.xl),
          _Footer(
            onScanAgain: () =>
                ref.read(scanControllerProvider.notifier).enterCamera(),
            onBackHome: () => context.go(AppRoutes.home),
            modelVersion: result.modelVersion,
            latency: result.inferenceLatency,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.result});
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Hasil Pemindaian',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ScanScoreBadge(
              band: result.score.band,
              score: result.score.value,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          result.score.band.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MacroBars extends StatelessWidget {
  const _MacroBars({required this.score});
  final ScanScore score;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: MacroTile(
            icon: Icons.local_fire_department_outlined,
            label: 'Kalori',
            value: score.kcalAdequacyPct.toStringAsFixed(0),
            unit: '%',
            color: const Color(0xFFE76F51),
            adequacyPct: (score.kcalAdequacyPct / 100).clamp(0, 1).toDouble(),
            dense: true,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroTile(
            icon: Icons.fitness_center_outlined,
            label: 'Protein',
            value: score.proteinAdequacyPct.toStringAsFixed(0),
            unit: '%',
            color: const Color(0xFF2A9D8F),
            adequacyPct:
                (score.proteinAdequacyPct / 100).clamp(0, 1).toDouble(),
            dense: true,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroTile(
            icon: Icons.opacity_outlined,
            label: 'Lemak',
            value: score.fatAdequacyPct.toStringAsFixed(0),
            unit: '%',
            color: const Color(0xFFE9C46A),
            adequacyPct: (score.fatAdequacyPct / 100).clamp(0, 1).toDouble(),
            dense: true,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroTile(
            icon: Icons.grain_outlined,
            label: 'Karbo',
            value: score.carbohydrateAdequacyPct.toStringAsFixed(0),
            unit: '%',
            color: const Color(0xFF6B705C),
            adequacyPct: (score.carbohydrateAdequacyPct / 100)
                .clamp(0, 1)
                .toDouble(),
            dense: true,
          ),
        ),
      ],
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.result});
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = result.totalNutrition;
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

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Total per porsi',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              cell('Kalori', '${n.kcal.toStringAsFixed(0)} kkal'),
              cell('Protein', '${n.proteinG.toStringAsFixed(1)} g'),
              cell('Lemak', '${n.fatG.toStringAsFixed(1)} g'),
              cell('Karbo', '${n.carbohydrateG.toStringAsFixed(1)} g'),
            ],
          ),
          if (result.score.notes.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            for (final String note in result.score.notes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.circle,
                      size: 6,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        note,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _AnomaliesCard extends StatelessWidget {
  const _AnomaliesCard({required this.anomalies});
  final List<ScanAnomaly> anomalies;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Catatan AI',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final ScanAnomaly a in anomalies)
                  Text(
                    '• ${a.displayName}',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassificationsList extends StatelessWidget {
  const _ClassificationsList({required this.classifications});
  final List<FoodClassification> classifications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Komposisi plate',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (int i = 0; i < classifications.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _ClassificationRow(item: classifications[i]),
        ],
      ],
    );
  }
}

class _ClassificationRow extends StatelessWidget {
  const _ClassificationRow({required this.item});
  final FoodClassification item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.restaurant_outlined,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.category.displayName} · '
                  '${item.estimatedPortionGrams.toStringAsFixed(0)} g · '
                  '${(item.confidence * 100).toStringAsFixed(0)}% confidence',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${item.nutrition.kcal.toStringAsFixed(0)} kkal · '
                  '${item.nutrition.proteinG.toStringAsFixed(1)} g protein · '
                  '${item.nutrition.fatG.toStringAsFixed(1)} g lemak · '
                  '${item.nutrition.carbohydrateG.toStringAsFixed(1)} g karbo',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.onScanAgain,
    required this.onBackHome,
    required this.modelVersion,
    required this.latency,
  });

  final VoidCallback onScanAgain;
  final VoidCallback onBackHome;
  final String modelVersion;
  final Duration latency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onBackHome,
                icon: const Icon(Icons.home_outlined),
                label: const Text('Beranda'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton.icon(
                onPressed: onScanAgain,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Pindai lagi'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Model: $modelVersion · ${latency.inMilliseconds} ms',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
