// MBGTrack — NutritionPanel.
//
// Composite block that renders the four headline macros (kcal / protein /
// fat / carbohydrate) plus secondary tiles (fiber, iron, calcium) and a
// vitamin chip strip. Drives the menu cards' nutrition row and the
// detail page's nutrition section.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/macro_tile.dart';

class NutritionPanel extends StatelessWidget {
  const NutritionPanel({
    required this.profile,
    super.key,
    this.dense = false,
    this.showSecondary = true,
    this.showVitamins = true,
  });

  final NutritionProfile profile;

  /// Compact mode for inline use inside list / grid cells.
  final bool dense;

  /// Show fiber / iron / calcium tiles when available.
  final bool showSecondary;

  /// Show the vitamin chip strip when the profile carries vitamins.
  final bool showVitamins;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _macrosRow(),
        if (showSecondary && _hasSecondary) ...<Widget>[
          SizedBox(height: dense ? AppSpacing.xs : AppSpacing.sm),
          _secondaryRow(),
        ],
        if (showVitamins && profile.vitamins.isNotEmpty) ...<Widget>[
          SizedBox(height: dense ? AppSpacing.sm : AppSpacing.md),
          Text(
            'Vitamin',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _vitaminStrip(context),
        ],
      ],
    );
  }

  bool get _hasSecondary =>
      profile.fiberG != null ||
      profile.ironMg != null ||
      profile.calciumMg != null;

  Widget _macrosRow() {
    return Row(
      children: <Widget>[
        Expanded(
          child: MacroTile(
            icon: Icons.local_fire_department_outlined,
            label: 'Kalori',
            value: profile.kcal.toStringAsFixed(0),
            unit: 'kkal',
            color: const Color(0xFFE76F51),
            dense: dense,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroTile(
            icon: Icons.fitness_center_outlined,
            label: 'Protein',
            value: profile.proteinG.toStringAsFixed(1),
            unit: 'g',
            color: const Color(0xFF2A9D8F),
            dense: dense,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroTile(
            icon: Icons.opacity_outlined,
            label: 'Lemak',
            value: profile.fatG.toStringAsFixed(1),
            unit: 'g',
            color: const Color(0xFFE9C46A),
            dense: dense,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroTile(
            icon: Icons.grain_outlined,
            label: 'Karbo',
            value: profile.carbohydrateG.toStringAsFixed(1),
            unit: 'g',
            color: const Color(0xFF6B705C),
            dense: dense,
          ),
        ),
      ],
    );
  }

  Widget _secondaryRow() {
    final tiles = <Widget>[
      if (profile.fiberG != null)
        MacroTile(
          label: 'Serat',
          value: profile.fiberG!.toStringAsFixed(1),
          unit: 'g',
          dense: true,
          icon: Icons.spa_outlined,
        ),
      if (profile.ironMg != null)
        MacroTile(
          label: 'Zat besi',
          value: profile.ironMg!.toStringAsFixed(1),
          unit: 'mg',
          dense: true,
          icon: Icons.bolt_outlined,
        ),
      if (profile.calciumMg != null)
        MacroTile(
          label: 'Kalsium',
          value: profile.calciumMg!.toStringAsFixed(0),
          unit: 'mg',
          dense: true,
          icon: Icons.medical_services_outlined,
        ),
    ];

    return Row(
      children: <Widget>[
        for (int i = 0; i < tiles.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }

  Widget _vitaminStrip(BuildContext context) {
    final entries = profile.vitamins.entries.toList()
      ..sort(
        (MapEntry<VitaminKey, double> a, MapEntry<VitaminKey, double> b) =>
            a.key.index.compareTo(b.key.index),
      );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: <Widget>[
        for (final MapEntry<VitaminKey, double> e in entries)
          _VitaminPill(label: 'Vit ${e.key.wire}', value: e.value, unit: e.key.unit),
      ],
    );
  }
}

class _VitaminPill extends StatelessWidget {
  const _VitaminPill({
    required this.label,
    required this.value,
    required this.unit,
  });
  final String label;
  final double value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '$label · ${_format(value)} $unit',
        style: theme.textTheme.labelSmall?.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _format(double v) {
    if (v >= 100) return v.toStringAsFixed(0);
    if (v >= 10) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }
}
