# assets/

Bundled assets, partitioned by purpose:

- `images/` — raster + vector brand and onboarding artwork.
- `icons/` — single-color glyph SVGs (use `flutter_svg`). Material Icons cover most needs; only add SVGs for brand-specific glyphs.
- `lottie/` — empty/error/loading micro-animations.
- `fonts/` — Inter family. Replace these placeholders with the actual TTF files before the first build.
- `ml/` — quantized TFLite models for the AI Food Scanner (Phase 5). Phase 1 leaves this empty.

`pubspec.yaml` already declares the directories; just drop files in and they're picked up.
