// MBGTrack — NutritionProfile.
//
// Per-portion nutrition value object. The fields here are exactly the
// macros + selected micronutrients that the AKG validator
// (architecture §6.3) checks against the active rule set, plus what the
// AI scanner (§6.6) emits for `cookingBatches/{id}/scans/{scanId}`
// (architecture §7.3 cookingBatches scans doc shape).
//
// Units:
//   - kcal  : kilocalories
//   - macros: grams
//   - micro : milligrams (iron, calcium) / micrograms (vitamin A)
//
// Vitamins are modeled as a single map so we can extend without
// changing call-sites. Common keys are exposed as named getters.

import 'package:equatable/equatable.dart';

class NutritionProfile extends Equatable {
  const NutritionProfile({
    required this.kcal,
    required this.proteinG,
    required this.fatG,
    required this.carbohydrateG,
    this.fiberG,
    this.ironMg,
    this.calciumMg,
    this.vitamins = const <VitaminKey, double>{},
  });

  /// Energy (kcal).
  final double kcal;

  /// Macronutrients (grams per portion).
  final double proteinG;
  final double fatG;
  final double carbohydrateG;
  final double? fiberG;

  /// Micronutrients tracked at the meal level.
  final double? ironMg;
  final double? calciumMg;

  /// Vitamins keyed by [VitaminKey]. Values are in the unit declared by
  /// the key (vitamin A = µg RAE, vitamin C = mg, etc.).
  final Map<VitaminKey, double> vitamins;

  double? vitamin(VitaminKey key) => vitamins[key];

  double get vitaminAUg => vitamins[VitaminKey.a] ?? 0;
  double get vitaminCMg => vitamins[VitaminKey.c] ?? 0;
  double get vitaminDUg => vitamins[VitaminKey.d] ?? 0;
  double get vitaminB12Ug => vitamins[VitaminKey.b12] ?? 0;

  /// Returns a new profile that aggregates [a] + [b]. Used to roll up
  /// individual menu items into a meal-level profile.
  static NutritionProfile sum(NutritionProfile a, NutritionProfile b) {
    final vits = <VitaminKey, double>{...a.vitamins};
    b.vitamins.forEach((VitaminKey key, double value) {
      vits[key] = (vits[key] ?? 0) + value;
    });
    return NutritionProfile(
      kcal: a.kcal + b.kcal,
      proteinG: a.proteinG + b.proteinG,
      fatG: a.fatG + b.fatG,
      carbohydrateG: a.carbohydrateG + b.carbohydrateG,
      fiberG: _nullableSum(a.fiberG, b.fiberG),
      ironMg: _nullableSum(a.ironMg, b.ironMg),
      calciumMg: _nullableSum(a.calciumMg, b.calciumMg),
      vitamins: vits,
    );
  }

  static double? _nullableSum(double? a, double? b) {
    if (a == null && b == null) return null;
    return (a ?? 0) + (b ?? 0);
  }

  /// Convenience constructor for items without micronutrient data.
  const NutritionProfile.macros({
    required this.kcal,
    required this.proteinG,
    required this.fatG,
    required this.carbohydrateG,
  })  : fiberG = null,
        ironMg = null,
        calciumMg = null,
        vitamins = const <VitaminKey, double>{};

  static const NutritionProfile zero = NutritionProfile(
    kcal: 0,
    proteinG: 0,
    fatG: 0,
    carbohydrateG: 0,
  );

  @override
  List<Object?> get props => <Object?>[
        kcal,
        proteinG,
        fatG,
        carbohydrateG,
        fiberG,
        ironMg,
        calciumMg,
        vitamins,
      ];
}

/// Stable wire keys for the vitamins panel.
enum VitaminKey {
  a,
  b1,
  b2,
  b3,
  b6,
  b9,
  b12,
  c,
  d,
  e,
  k;

  String get wire {
    switch (this) {
      case VitaminKey.a:
        return 'A';
      case VitaminKey.b1:
        return 'B1';
      case VitaminKey.b2:
        return 'B2';
      case VitaminKey.b3:
        return 'B3';
      case VitaminKey.b6:
        return 'B6';
      case VitaminKey.b9:
        return 'B9';
      case VitaminKey.b12:
        return 'B12';
      case VitaminKey.c:
        return 'C';
      case VitaminKey.d:
        return 'D';
      case VitaminKey.e:
        return 'E';
      case VitaminKey.k:
        return 'K';
    }
  }

  static VitaminKey? fromWire(String? wire) {
    if (wire == null) return null;
    for (final VitaminKey key in VitaminKey.values) {
      if (key.wire == wire) return key;
    }
    return null;
  }

  /// Unit suffix for UI rendering.
  String get unit {
    switch (this) {
      case VitaminKey.a:
      case VitaminKey.d:
      case VitaminKey.b9:
      case VitaminKey.b12:
      case VitaminKey.k:
        return 'µg';
      case VitaminKey.b1:
      case VitaminKey.b2:
      case VitaminKey.b3:
      case VitaminKey.b6:
      case VitaminKey.c:
      case VitaminKey.e:
        return 'mg';
    }
  }
}
