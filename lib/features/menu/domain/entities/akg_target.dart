// MBGTrack — AKG (Angka Kecukupan Gizi) target.
//
// Mirrors `akgRules/{ruleId}` from architecture §7.2. Holds the daily
// adequacy targets for one [AgeBand] (and optionally a region override).
// The validator scores a [NutritionProfile] against these targets to
// produce an [AkgIndicator].
//
// Targets follow Permenkes No. 28 / 2019 (AKG Indonesia) order of
// magnitude; concrete numbers live in the fixture registry until the
// rule set is loaded from Firestore in Phase 5.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

class AkgTarget extends Equatable {
  const AkgTarget({
    required this.ageBand,
    required this.kcalTarget,
    required this.proteinG,
    required this.fatG,
    required this.carbohydrateG,
    this.fiberG,
    this.ironMg,
    this.calciumMg,
    this.vitamins = const <VitaminKey, double>{},
    this.regionCode,
    this.ruleId,
  });

  final AgeBand ageBand;

  /// Recommended daily intake (per portion target = daily / portionsPerDay
  /// — handled by the validator, not stored here).
  final double kcalTarget;
  final double proteinG;
  final double fatG;
  final double carbohydrateG;
  final double? fiberG;
  final double? ironMg;
  final double? calciumMg;
  final Map<VitaminKey, double> vitamins;

  /// Optional regional override (e.g. coastal regions with different iodine
  /// targets). Null means the national default applies.
  final String? regionCode;

  /// `akgRules/{ruleId}` document id once loaded from Firestore.
  final String? ruleId;

  @override
  List<Object?> get props => <Object?>[
        ageBand,
        kcalTarget,
        proteinG,
        fatG,
        carbohydrateG,
        fiberG,
        ironMg,
        calciumMg,
        vitamins,
        regionCode,
        ruleId,
      ];
}
