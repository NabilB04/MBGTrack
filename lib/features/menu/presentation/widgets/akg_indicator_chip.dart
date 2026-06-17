// MBGTrack — AkgIndicatorChip.
//
// Headline AKG traffic-light pill (green / yellow / red) shown on every
// menu card and at the top of the menu detail page. The chip is the
// primary surface of architecture §6.3's "AKG validator" output, so the
// labels are always Indonesian (the program's primary locale).

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';

class AkgIndicatorChip extends StatelessWidget {
  const AkgIndicatorChip({
    required this.indicator,
    super.key,
    this.score,
    this.dense = false,
  });

  /// Which traffic-light variant to render.
  final AkgIndicator indicator;

  /// Optional numeric score appended after the label (`87.0`).
  final double? score;

  /// `true` shrinks padding for inline placement (e.g. weekly grid cells).
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _paletteFor(indicator);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.fill,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: palette.border, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? AppSpacing.sm : AppSpacing.md,
          vertical: dense ? AppSpacing.xxs : AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: dense ? 8 : 10,
              height: dense ? 8 : 10,
              decoration: BoxDecoration(
                color: palette.dot,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: dense ? AppSpacing.xs : AppSpacing.sm),
            Text(
              indicator.displayName,
              style: (dense
                      ? theme.textTheme.labelSmall
                      : theme.textTheme.labelMedium)
                  ?.copyWith(
                color: palette.onFill,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (score != null) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              Text(
                '· ${score!.toStringAsFixed(0)}',
                style: (dense
                        ? theme.textTheme.labelSmall
                        : theme.textTheme.labelMedium)
                    ?.copyWith(
                  color: palette.onFill.withValues(alpha: 0.85),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tiny color triple used by the chip. Exposed so the cards / pages can
/// keep their own headlines / borders in sync without redeclaring the
/// palette.
class AkgIndicatorPalette {
  const AkgIndicatorPalette({
    required this.fill,
    required this.border,
    required this.dot,
    required this.onFill,
  });
  final Color fill;
  final Color border;
  final Color dot;
  final Color onFill;
}

AkgIndicatorPalette akgPalette(AkgIndicator indicator) =>
    _paletteFor(indicator);

AkgIndicatorPalette _paletteFor(AkgIndicator indicator) {
  switch (indicator) {
    case AkgIndicator.green:
      return const AkgIndicatorPalette(
        fill: Color(0xFFE6F4EA),
        border: Color(0xFFB7DFC2),
        dot: AppColors.success,
        onFill: AppColors.primaryDark,
      );
    case AkgIndicator.yellow:
      return const AkgIndicatorPalette(
        fill: Color(0xFFFFF4DB),
        border: Color(0xFFF2D08A),
        dot: AppColors.warning,
        onFill: Color(0xFF7A4A00),
      );
    case AkgIndicator.red:
      return const AkgIndicatorPalette(
        fill: Color(0xFFFCE9E9),
        border: Color(0xFFEFB7B7),
        dot: AppColors.danger,
        onFill: Color(0xFF7A1F1F),
      );
  }
}
