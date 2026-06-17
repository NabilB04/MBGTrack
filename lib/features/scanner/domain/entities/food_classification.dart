// MBGTrack — AI Food Scanner: FoodClassification.
//
// One predicted food item on the plate. Returned by the on-device TFLite
// multi-head model (architecture §12.3) — top-k labels + confidence,
// plate segmentation mask area, and the regressed portion in grams.
//
// The mapper resolves [foodCatalogId] to a real [`MenuItem`] when the
// label matches a known TKPI entry; mismatches surface to the result
// page as "Tidak dikenali" so the operator can pick a fallback from the
// menu plan (architecture §12.8 fallbacks).

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

class FoodClassification extends Equatable {
  const FoodClassification({
    required this.label,
    required this.category,
    required this.confidence,
    required this.estimatedPortionGrams,
    required this.nutrition,
    this.foodCatalogId,
    this.boundingBoxNormalized,
    this.maskAreaPct,
    this.alternativeLabels = const <String>[],
  });

  /// Display label ("Nasi Putih", "Telur Balado").
  final String label;

  /// Plate role for AKG weighting (staple / animal protein / etc.).
  final MenuItemCategory category;

  /// Top-1 softmax confidence (0..1).
  final double confidence;

  /// Regressed portion size for the detected region in grams.
  final double estimatedPortionGrams;

  /// Per-portion nutrition derived from the TKPI table after mapping the
  /// label to a `foodCatalog` row. Already scaled to
  /// [estimatedPortionGrams] (the mapper normalizes from the catalog's
  /// per-100g entry).
  final NutritionProfile nutrition;

  /// Reference into `foodCatalog/{foodId}` once the label resolves.
  /// Null when the model returned a class we can't reconcile yet.
  final String? foodCatalogId;

  /// Normalized (0..1) bounding box `(left, top, width, height)`. Used
  /// to overlay rectangles on the preview image. Null for whole-plate
  /// classifications.
  final List<double>? boundingBoxNormalized;

  /// Fraction of the plate occupied by this item, derived from the
  /// segmentation mask. Used for portion sanity checks.
  final double? maskAreaPct;

  /// Top-k alternative labels in confidence order, excluding [label].
  /// Surfaced in the result page when the operator wants to override.
  final List<String> alternativeLabels;

  @override
  List<Object?> get props => <Object?>[
        label,
        category,
        confidence,
        estimatedPortionGrams,
        nutrition,
        foodCatalogId,
        boundingBoxNormalized,
        maskAreaPct,
        alternativeLabels,
      ];
}
