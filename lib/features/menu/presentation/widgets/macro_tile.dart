// MBGTrack — MacroTile.
//
// Compact macro / micro tile (kcal, protein, fat, carbohydrate, fiber,
// iron, calcium, vitamin). Used in a row on menu cards and in a grid on
// the menu detail page.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';

class MacroTile extends StatelessWidget {
  const MacroTile({
    required this.label,
    required this.value,
    super.key,
    this.unit,
    this.icon,
    this.color,
    this.adequacyPct,
    this.dense = false,
  });

  /// Localized label ("Kalori", "Protein", "Vitamin C"…).
  final String label;

  /// Numeric value already formatted (`'520'`, `'12.4'`).
  final String value;

  /// Optional unit suffix appended after [value] ("kkal", "g", "mg").
  final String? unit;

  /// Leading icon (e.g. `Icons.local_fire_department`).
  final IconData? icon;

  /// Optional accent color for the value text + icon.
  final Color? color;

  /// Optional adequacy fraction (0..1) drawn as a thin bar at the bottom.
  /// Primarily used by the AKG breakdown grid.
  final double? adequacyPct;

  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    final padV = dense ? AppSpacing.sm : AppSpacing.md;
    final padH = dense ? AppSpacing.sm : AppSpacing.md;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: dense ? 14 : 18, color: accent),
                SizedBox(width: dense ? AppSpacing.xs : AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (dense
                          ? theme.textTheme.labelSmall
                          : theme.textTheme.labelMedium)
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          SizedBox(height: dense ? AppSpacing.xxs : AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                value,
                style: (dense
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.titleLarge)
                    ?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (unit != null) ...<Widget>[
                const SizedBox(width: 4),
                Text(
                  unit!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
          if (adequacyPct != null) ...<Widget>[
            SizedBox(height: dense ? AppSpacing.xs : AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: LinearProgressIndicator(
                value: adequacyPct!.clamp(0, 1).toDouble(),
                minHeight: 4,
                backgroundColor: accent.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
