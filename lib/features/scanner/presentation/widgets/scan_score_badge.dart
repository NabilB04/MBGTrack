// MBGTrack — ScanScoreBadge.
//
// Headline excellent / good / needs improvement / poor pill shown on
// the result page and on the home dashboard's recent-scan tile. Sister
// widget of [`AkgIndicatorChip`](../../../menu/presentation/widgets/akg_indicator_chip.dart:1)
// — different palette + different bands so kitchen staff don't confuse
// the two surfaces.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_score.dart';

class ScanScoreBadge extends StatelessWidget {
  const ScanScoreBadge({
    required this.band,
    super.key,
    this.score,
    this.dense = false,
  });

  final ScanScoreBand band;
  final double? score;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = scanScorePalette(band);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.fill,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? AppSpacing.sm : AppSpacing.md,
          vertical: dense ? AppSpacing.xxs : AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(palette.icon, size: dense ? 14 : 18, color: palette.dot),
            SizedBox(width: dense ? AppSpacing.xs : AppSpacing.sm),
            Text(
              band.displayName,
              style: (dense
                      ? theme.textTheme.labelSmall
                      : theme.textTheme.labelMedium)
                  ?.copyWith(
                color: palette.onFill,
                fontWeight: FontWeight.w700,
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

class ScanScorePalette {
  const ScanScorePalette({
    required this.fill,
    required this.border,
    required this.dot,
    required this.onFill,
    required this.icon,
  });
  final Color fill;
  final Color border;
  final Color dot;
  final Color onFill;
  final IconData icon;
}

ScanScorePalette scanScorePalette(ScanScoreBand band) {
  switch (band) {
    case ScanScoreBand.excellent:
      return const ScanScorePalette(
        fill: Color(0xFFE6F4EA),
        border: Color(0xFFB7DFC2),
        dot: AppColors.success,
        onFill: AppColors.primaryDark,
        icon: Icons.verified_outlined,
      );
    case ScanScoreBand.good:
      return const ScanScorePalette(
        fill: Color(0xFFE7F2FB),
        border: Color(0xFFB6D5EE),
        dot: AppColors.info,
        onFill: Color(0xFF0F3D62),
        icon: Icons.thumb_up_alt_outlined,
      );
    case ScanScoreBand.needsImprovement:
      return const ScanScorePalette(
        fill: Color(0xFFFFF4DB),
        border: Color(0xFFF2D08A),
        dot: AppColors.warning,
        onFill: Color(0xFF7A4A00),
        icon: Icons.tune,
      );
    case ScanScoreBand.poor:
      return const ScanScorePalette(
        fill: Color(0xFFFCE9E9),
        border: Color(0xFFEFB7B7),
        dot: AppColors.danger,
        onFill: Color(0xFF7A1F1F),
        icon: Icons.warning_amber_rounded,
      );
  }
}
