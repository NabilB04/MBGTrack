// MBGTrack — MenuItemTile.
//
// Single-item row used inside the menu detail page (one row per food on
// the plate). Renders the photo (or category icon), name, category +
// portion, allergens, and a one-line nutrition summary.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';

class MenuItemTile extends StatelessWidget {
  const MenuItemTile({required this.item, super.key});

  final MenuItem item;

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
          _Thumbnail(item: item),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${item.category.displayName} · ${item.portionGrams.toStringAsFixed(0)} g',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    _NutritionPill(
                      label: '${item.nutrition.kcal.toStringAsFixed(0)} kkal',
                      color: const Color(0xFFE76F51),
                    ),
                    _NutritionPill(
                      label:
                          '${item.nutrition.proteinG.toStringAsFixed(1)} g protein',
                      color: const Color(0xFF2A9D8F),
                    ),
                    _NutritionPill(
                      label: '${item.nutrition.fatG.toStringAsFixed(1)} g lemak',
                      color: const Color(0xFFE9C46A),
                    ),
                    _NutritionPill(
                      label:
                          '${item.nutrition.carbohydrateG.toStringAsFixed(1)} g karbo',
                      color: const Color(0xFF6B705C),
                    ),
                  ],
                ),
                if (item.allergens.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: AppColors.warning,
                      ),
                      Text(
                        'Alergen:',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      for (final String a in item.allergens)
                        Text(
                          a,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: const Color(0xFF7A4A00),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item});
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final iconData = _iconFor(item.category);
    final placeholder = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(iconData, color: AppColors.primaryDark),
    );

    if (item.photoUrl == null || item.photoUrl!.isEmpty) {
      return placeholder;
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Image.network(
        item.photoUrl!,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext _, Object __, StackTrace? ___) =>
            placeholder,
        loadingBuilder: (
          BuildContext _,
          Widget child,
          ImageChunkEvent? progress,
        ) {
          if (progress == null) return child;
          return placeholder;
        },
      ),
    );
  }

  IconData _iconFor(MenuItemCategory cat) {
    switch (cat) {
      case MenuItemCategory.staple:
        return Icons.rice_bowl_outlined;
      case MenuItemCategory.animalProtein:
        return Icons.set_meal_outlined;
      case MenuItemCategory.plantProtein:
        return Icons.spa_outlined;
      case MenuItemCategory.vegetable:
        return Icons.eco_outlined;
      case MenuItemCategory.fruit:
        return Icons.apple_outlined;
      case MenuItemCategory.dairy:
        return Icons.local_drink_outlined;
      case MenuItemCategory.soup:
        return Icons.soup_kitchen_outlined;
      case MenuItemCategory.condiment:
        return Icons.icecream_outlined;
      case MenuItemCategory.snack:
        return Icons.cookie_outlined;
    }
  }
}

class _NutritionPill extends StatelessWidget {
  const _NutritionPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
