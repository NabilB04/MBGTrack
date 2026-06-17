// MBGTrack — Mock TFLite classifier.
//
// Phase 5 stand-in for the production multi-head TFLite model
// (architecture §12.3). Wraps [PlaceholderTfliteRunner] with a
// deterministic seeder that picks 3–5 plate items from the food catalog
// keyed by a hash of the captured-image's byte length.
//
// The picks are *biased*, not random:
//   - Always include exactly one staple (nasi),
//   - Always include exactly one animal protein,
//   - 70% of plates include a vegetable,
//   - 50% of plates include a fruit,
//   - 30% include dairy.
//
// Confidence values land in [0.62..0.96] so the result page exercises
// both "high confidence ✅" and "borderline" branches. When tests need
// determinism they override `confidenceForLabel` / `expectedFoods`.

import 'dart:math' as math;

import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';
import 'package:mbgtrack/features/scanner/data/fixtures/food_catalog.dart';
import 'package:mbgtrack/features/scanner/data/ml/tflite_runner.dart';
import 'package:mbgtrack/features/scanner/data/preprocessing/image_preprocessor.dart';

/// Builds a [PlaceholderTfliteRunner] whose `classify(...)` returns a
/// realistic plate composition. The factory accepts overrides so tests
/// can pin label sets / confidences without spinning up a custom runner.
TfliteRunner buildMockClassifier({
  String modelVersion = 'mbg-tflite-food-classifier-v0.1-mock',
  Duration warmupDelay = const Duration(milliseconds: 120),
  Duration inferenceDelay = const Duration(milliseconds: 380),
  List<String>? forcedLabels,
  Map<String, double>? confidenceForLabel,
  int? seed,
}) {
  return PlaceholderTfliteRunner(
    modelVersion: modelVersion,
    warmupDelay: warmupDelay,
    onClassify: (PreprocessedFrame frame) async {
      if (inferenceDelay > Duration.zero) {
        await Future<void>.delayed(inferenceDelay);
      }
      // Use either the forced labels (deterministic in tests) or pick
      // from the catalog seeded by the frame's byte length so widget
      // tests exercise different plates without flaking.
      final labels = forcedLabels ?? _pickPlate(seed ?? frame.bytes.length);
      return labels
          .map(
            (String label) => _buildClassification(
              label,
              seedHint: seed ?? frame.bytes.length,
              confidenceOverride: confidenceForLabel?[label],
            ),
          )
          .whereType<TfliteClassification>()
          .toList(growable: false);
    },
  );
}

/// Picks 3–5 catalog labels using the bias rules described above.
List<String> _pickPlate(int seed) {
  final rng = math.Random(seed);
  final picks = <String>[
    _staples[rng.nextInt(_staples.length)],
    _animalProteins[rng.nextInt(_animalProteins.length)],
  ];
  if (rng.nextDouble() < 0.7) {
    picks.add(_vegetables[rng.nextInt(_vegetables.length)]);
  }
  if (rng.nextDouble() < 0.5) {
    picks.add(_fruits[rng.nextInt(_fruits.length)]);
  }
  if (rng.nextDouble() < 0.3) {
    picks.add(_dairy[rng.nextInt(_dairy.length)]);
  }
  return picks;
}

TfliteClassification? _buildClassification(
  String label, {
  required int seedHint,
  double? confidenceOverride,
}) {
  final entry = foodCatalogByLabel(label);
  if (entry == null) return null;

  final rng = math.Random(seedHint ^ label.hashCode);
  final confidence =
      confidenceOverride ?? (0.62 + rng.nextDouble() * 0.34); // [0.62..0.96]
  final portionGrams = _portionFor(entry.category, rng);
  final maskAreaPct = _maskAreaFor(entry.category, rng);
  final bbox = <double>[
    rng.nextDouble() * 0.5,
    rng.nextDouble() * 0.5,
    0.25 + rng.nextDouble() * 0.35,
    0.25 + rng.nextDouble() * 0.35,
  ];

  return TfliteClassification(
    label: label,
    confidence: double.parse(confidence.clamp(0.0, 1.0).toStringAsFixed(3)),
    portionGrams: portionGrams,
    maskAreaPct: maskAreaPct,
    boundingBoxNormalized: bbox,
  );
}

/// Realistic per-portion grams per category.
double _portionFor(MenuItemCategory cat, math.Random rng) {
  switch (cat) {
    case MenuItemCategory.staple:
      return 150 + rng.nextDouble() * 80;
    case MenuItemCategory.animalProtein:
      return 60 + rng.nextDouble() * 40;
    case MenuItemCategory.plantProtein:
      return 50 + rng.nextDouble() * 30;
    case MenuItemCategory.vegetable:
      return 70 + rng.nextDouble() * 50;
    case MenuItemCategory.fruit:
      return 80 + rng.nextDouble() * 50;
    case MenuItemCategory.dairy:
      return 200 + rng.nextDouble() * 50;
    case MenuItemCategory.soup:
      return 80 + rng.nextDouble() * 60;
    case MenuItemCategory.condiment:
      return 10 + rng.nextDouble() * 15;
    case MenuItemCategory.snack:
      return 40 + rng.nextDouble() * 40;
  }
}

double _maskAreaFor(MenuItemCategory cat, math.Random rng) {
  switch (cat) {
    case MenuItemCategory.staple:
      return 0.30 + rng.nextDouble() * 0.10;
    case MenuItemCategory.animalProtein:
      return 0.15 + rng.nextDouble() * 0.10;
    case MenuItemCategory.plantProtein:
      return 0.10 + rng.nextDouble() * 0.10;
    case MenuItemCategory.vegetable:
      return 0.15 + rng.nextDouble() * 0.10;
    case MenuItemCategory.fruit:
      return 0.10 + rng.nextDouble() * 0.10;
    case MenuItemCategory.dairy:
      return 0.10 + rng.nextDouble() * 0.05;
    default:
      return 0.05 + rng.nextDouble() * 0.05;
  }
}

const List<String> _staples = <String>['nasi_putih', 'nasi_merah'];
const List<String> _animalProteins = <String>[
  'telur_balado',
  'ayam_goreng',
  'ikan_kembung_goreng',
];
const List<String> _vegetables = <String>['tumis_kangkung', 'sayur_bayam'];
const List<String> _fruits = <String>['pisang_ambon', 'jeruk_manis'];
const List<String> _dairy = <String>['susu_uht'];
