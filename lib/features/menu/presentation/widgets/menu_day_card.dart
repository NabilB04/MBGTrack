// MBGTrack — MenuDayCard.
//
// Tappable card representing one day's menu in the daily and monthly
// lists. Shows the hero photo, AKG indicator, title, headline macros,
// and a date label. The weekly grid uses [MenuWeekTile] (a denser variant)
// so the card can stay generous on phones.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_indicator_chip.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_hero_photo.dart';

class MenuDayCard extends StatelessWidget {
  const MenuDayCard({
    required this.menu,
    super.key,
    this.onTap,
    this.dateLabel,
  });

  final Menu menu;
  final VoidCallback? onTap;

  /// Pre-formatted date label, e.g. "Senin, 8 Juni". Falls back to the
  /// raw `dateOps` if not supplied.
  final String? dateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = menu.totalNutrition;

    return Material(
      color: theme.colorScheme.surface,
      elevation: AppElevation.level1,
      shadowColor: AppColors.border.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MenuHeroPhoto(
                title: menu.title,
                indicator: menu.akg.indicator,
                photoUrl: menu.heroPhotoUrl,
                seed: menu.id,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      dateLabel ?? menu.dateOps,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AkgIndicatorChip(
                    indicator: menu.akg.indicator,
                    score: menu.akg.score,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                menu.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              _MacroSummary(profile: n),
              if (menu.allergenSummary.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                _AllergensRow(allergens: menu.allergenSummary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroSummary extends StatelessWidget {
  const _MacroSummary({required this.profile});
  final NutritionProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget macro(String label, String value) {
      return Column(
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
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        macro('Kalori', '${profile.kcal.toStringAsFixed(0)} kkal'),
        macro('Protein', '${profile.proteinG.toStringAsFixed(1)} g'),
        macro('Lemak', '${profile.fatG.toStringAsFixed(1)} g'),
        macro('Karbo', '${profile.carbohydrateG.toStringAsFixed(1)} g'),
      ],
    );
  }
}

class _AllergensRow extends StatelessWidget {
  const _AllergensRow({required this.allergens});
  final List<String> allergens;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Icon(
          Icons.warning_amber_rounded,
          size: 14,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        Text(
          'Alergen:',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        for (final String a in allergens)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              a,
              style: theme.textTheme.labelSmall?.copyWith(
                color: const Color(0xFF7A4A00),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
