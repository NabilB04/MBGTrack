// MBGTrack — AkgComplianceBreakdown.
//
// Per-nutrient adequacy chart shown on the menu detail page and the
// dedicated `/menu/:id/akg` page. Each row renders the nutrient name,
// the absolute "covered / target" delta, and a horizontal bar shaded by
// adequacy band (>=100 dark green, >=90 green, >=75 yellow, <75 red).
//
// Reads only the [AkgEvaluation] computed by `evaluate_akg.dart` so the
// UI never re-derives scoring rules.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

class AkgComplianceBreakdown extends StatelessWidget {
  const AkgComplianceBreakdown({required this.evaluation, super.key});

  final AkgEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = evaluation.target;
    final p = evaluation.profile;

    final rows = <_AkgRow>[
      _AkgRow(
        label: 'Kalori',
        unit: 'kkal',
        covered: p.kcal,
        target: t.kcalTarget,
        adequacyPct: evaluation.kcalAdequacyPct,
      ),
      _AkgRow(
        label: 'Protein',
        unit: 'g',
        covered: p.proteinG,
        target: t.proteinG,
        adequacyPct: evaluation.proteinAdequacyPct,
      ),
      _AkgRow(
        label: 'Lemak',
        unit: 'g',
        covered: p.fatG,
        target: t.fatG,
        adequacyPct: evaluation.fatAdequacyPct,
      ),
      _AkgRow(
        label: 'Karbohidrat',
        unit: 'g',
        covered: p.carbohydrateG,
        target: t.carbohydrateG,
        adequacyPct: evaluation.carbohydrateAdequacyPct,
      ),
      if (evaluation.fiberAdequacyPct != null && t.fiberG != null)
        _AkgRow(
          label: 'Serat',
          unit: 'g',
          covered: p.fiberG ?? 0,
          target: t.fiberG!,
          adequacyPct: evaluation.fiberAdequacyPct!,
        ),
      if (evaluation.ironAdequacyPct != null && t.ironMg != null)
        _AkgRow(
          label: 'Zat besi',
          unit: 'mg',
          covered: p.ironMg ?? 0,
          target: t.ironMg!,
          adequacyPct: evaluation.ironAdequacyPct!,
        ),
      if (evaluation.calciumAdequacyPct != null && t.calciumMg != null)
        _AkgRow(
          label: 'Kalsium',
          unit: 'mg',
          covered: p.calciumMg ?? 0,
          target: t.calciumMg!,
          adequacyPct: evaluation.calciumAdequacyPct!,
        ),
      ...evaluation.vitaminAdequacyPct.entries.map(
        (MapEntry<VitaminKey, double> e) => _AkgRow(
          label: 'Vitamin ${e.key.wire}',
          unit: e.key.unit,
          covered: p.vitamins[e.key] ?? 0,
          target: t.vitamins[e.key] ?? 0,
          adequacyPct: e.value,
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Rincian Pemenuhan AKG',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _AkgRowView(row: rows[i]),
        ],
        if (evaluation.notes.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            'Catatan',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final String note in evaluation.notes)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.circle, size: 6, color: AppColors.warning),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      note,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _AkgRow {
  const _AkgRow({
    required this.label,
    required this.unit,
    required this.covered,
    required this.target,
    required this.adequacyPct,
  });
  final String label;
  final String unit;
  final double covered;
  final double target;
  final double adequacyPct;
}

class _AkgRowView extends StatelessWidget {
  const _AkgRowView({required this.row});
  final _AkgRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _adequacyColor(row.adequacyPct);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                row.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${_format(row.covered)} / ${_format(row.target)} ${row.unit}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${row.adequacyPct.toStringAsFixed(0)}%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: LinearProgressIndicator(
            value: (row.adequacyPct / 100).clamp(0, 1).toDouble(),
            minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  String _format(double v) {
    if (v >= 100) return v.toStringAsFixed(0);
    if (v >= 10) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }

  Color _adequacyColor(double pct) {
    if (pct >= 100) return AppColors.primaryDark;
    if (pct >= 90) return AppColors.success;
    if (pct >= 75) return AppColors.warning;
    return AppColors.danger;
  }
}
