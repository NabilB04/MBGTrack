// MBGTrack — MenuHeroPhoto.
//
// Reusable hero block: a 16:9 (or square in dense mode) image that falls
// back to a deterministic gradient placeholder seeded by the menu id /
// title when no photo URL exists yet. Photos for menus arrive
// progressively (architecture §6.5 — kitchen captures the actual cooked
// portion), so the cards must render gracefully without one.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_indicator_chip.dart';

class MenuHeroPhoto extends StatelessWidget {
  const MenuHeroPhoto({
    required this.title,
    required this.indicator,
    super.key,
    this.photoUrl,
    this.aspectRatio = 16 / 9,
    this.borderRadius,
    this.seed,
  });

  /// Menu / item title used for the placeholder text + gradient seed.
  final String title;

  /// Optional explicit seed (e.g. menu id) so two menus with the same
  /// title still draw distinct gradients.
  final String? seed;

  /// Cloud Storage URL or `gs://` path. When null, the placeholder is shown.
  final String? photoUrl;

  /// Drives the AKG indicator chip overlaid on the bottom-left.
  final AkgIndicator indicator;

  final double aspectRatio;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.lg);
    return ClipRRect(
      borderRadius: radius,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _Background(photoUrl: photoUrl, seed: seed ?? title, title: title),
            // Subtle gradient over the bottom for legibility.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.transparent,
                    Color(0x66000000),
                  ],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.md,
              bottom: AppSpacing.md,
              child: AkgIndicatorChip(indicator: indicator, dense: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _Background extends StatelessWidget {
  const _Background({
    required this.photoUrl,
    required this.seed,
    required this.title,
  });
  final String? photoUrl;
  final String seed;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = _gradientFor(seed);

    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );

    if (photoUrl == null || photoUrl!.isEmpty) return placeholder;

    return Image.network(
      photoUrl!,
      fit: BoxFit.cover,
      errorBuilder: (BuildContext _, Object __, StackTrace? ___) => placeholder,
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? progress,
      ) {
        if (progress == null) return child;
        return placeholder;
      },
    );
  }

  List<Color> _gradientFor(String seedText) {
    var hash = 0;
    for (final int code in seedText.codeUnits) {
      hash = (hash * 31 + code) & 0x7FFFFFFF;
    }
    final palettes = <List<Color>>[
      <Color>[const Color(0xFF1B7F4F), const Color(0xFF2A9D8F)],
      <Color>[const Color(0xFFE76F51), const Color(0xFFF2A93B)],
      <Color>[const Color(0xFF2A9D8F), const Color(0xFF6B705C)],
      <Color>[const Color(0xFFE9C46A), const Color(0xFFE76F51)],
      <Color>[const Color(0xFF457B9D), const Color(0xFF1B7F4F)],
    ];
    return palettes[hash % palettes.length];
  }
}
