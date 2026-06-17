// MBGTrack — AKG target fixtures.
//
// Phase 4 ships without the `akgRules/{ruleId}` collection. The mock
// repository and the AKG validator pull defaults from this registry so
// the UI can render real, defensible numbers.
//
// Sources / order of magnitude:
//   - Permenkes No. 28 / 2019 — AKG Indonesia daily targets.
//   - SPPG MBG menu guidance — typical lunch portion ≈ 35% of daily.
//
// Each [AkgTarget] is the daily floor for the cohort. The validator
// scales it to "per-portion" by dividing by [portionsPerDay] (3 by
// default — breakfast, lunch, snack — per architecture §6.3).

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_target.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

/// Default number of portions per day. The MBG program typically funds
/// one mid-day meal per child, but the AKG comparison is against the
/// daily total, so when scoring a single meal we divide the daily target
/// by this many slots to get a fair "per-meal" target.
const int kDefaultPortionsPerDay = 3;

/// Returns the daily AKG target for [ageBand]. [regionCode] is reserved
/// for Phase 5 regional overrides.
AkgTarget akgTargetFor(AgeBand ageBand, {String? regionCode}) {
  return _targetsByAgeBand[ageBand] ?? _targetsByAgeBand[AgeBand.primary]!;
}

/// Returns a per-meal target (daily / portions). Used when scoring a
/// single [MealSlot] vs a single [Menu]'s total.
AkgTarget perMealTarget(
  AgeBand ageBand, {
  int portionsPerDay = kDefaultPortionsPerDay,
}) {
  final daily = akgTargetFor(ageBand);
  return _scale(daily, 1 / portionsPerDay);
}

AkgTarget _scale(AkgTarget t, double factor) {
  final vits = <VitaminKey, double>{};
  t.vitamins.forEach((VitaminKey k, double v) => vits[k] = v * factor);
  return AkgTarget(
    ageBand: t.ageBand,
    kcalTarget: t.kcalTarget * factor,
    proteinG: t.proteinG * factor,
    fatG: t.fatG * factor,
    carbohydrateG: t.carbohydrateG * factor,
    fiberG: t.fiberG == null ? null : t.fiberG! * factor,
    ironMg: t.ironMg == null ? null : t.ironMg! * factor,
    calciumMg: t.calciumMg == null ? null : t.calciumMg! * factor,
    vitamins: vits,
    regionCode: t.regionCode,
    ruleId: t.ruleId,
  );
}

final Map<AgeBand, AkgTarget> _targetsByAgeBand = <AgeBand, AkgTarget>{
  // 4–6 yo. Daily ≈ 1400 kcal.
  AgeBand.earlyChildhood: const AkgTarget(
    ageBand: AgeBand.earlyChildhood,
    kcalTarget: 1400,
    proteinG: 25,
    fatG: 50,
    carbohydrateG: 220,
    fiberG: 20,
    ironMg: 10,
    calciumMg: 1000,
    ruleId: 'akg_early_childhood_v1',
    vitamins: <VitaminKey, double>{
      VitaminKey.a: 450,
      VitaminKey.c: 45,
      VitaminKey.d: 15,
      VitaminKey.b12: 1.5,
    },
  ),

  // 7–12 yo. Daily ≈ 1850 kcal (mixed gender average).
  AgeBand.primary: const AkgTarget(
    ageBand: AgeBand.primary,
    kcalTarget: 1850,
    proteinG: 40,
    fatG: 65,
    carbohydrateG: 280,
    fiberG: 28,
    ironMg: 10,
    calciumMg: 1100,
    ruleId: 'akg_primary_v1',
    vitamins: <VitaminKey, double>{
      VitaminKey.a: 500,
      VitaminKey.c: 50,
      VitaminKey.d: 15,
      VitaminKey.b12: 2.0,
    },
  ),

  // 13–15 yo. Daily ≈ 2100 kcal.
  AgeBand.juniorSecondary: const AkgTarget(
    ageBand: AgeBand.juniorSecondary,
    kcalTarget: 2100,
    proteinG: 60,
    fatG: 75,
    carbohydrateG: 320,
    fiberG: 33,
    ironMg: 14,
    calciumMg: 1200,
    ruleId: 'akg_junior_secondary_v1',
    vitamins: <VitaminKey, double>{
      VitaminKey.a: 600,
      VitaminKey.c: 65,
      VitaminKey.d: 15,
      VitaminKey.b12: 2.4,
    },
  ),

  // 16–18 yo. Daily ≈ 2400 kcal.
  AgeBand.seniorSecondary: const AkgTarget(
    ageBand: AgeBand.seniorSecondary,
    kcalTarget: 2400,
    proteinG: 70,
    fatG: 85,
    carbohydrateG: 360,
    fiberG: 35,
    ironMg: 15,
    calciumMg: 1200,
    ruleId: 'akg_senior_secondary_v1',
    vitamins: <VitaminKey, double>{
      VitaminKey.a: 650,
      VitaminKey.c: 75,
      VitaminKey.d: 15,
      VitaminKey.b12: 2.4,
    },
  ),

  // Pregnant women. Daily ≈ 2400 kcal.
  AgeBand.pregnant: const AkgTarget(
    ageBand: AgeBand.pregnant,
    kcalTarget: 2400,
    proteinG: 80,
    fatG: 80,
    carbohydrateG: 365,
    fiberG: 36,
    ironMg: 27,
    calciumMg: 1200,
    ruleId: 'akg_pregnant_v1',
    vitamins: <VitaminKey, double>{
      VitaminKey.a: 900,
      VitaminKey.c: 85,
      VitaminKey.d: 15,
      VitaminKey.b12: 2.6,
    },
  ),

  // Lactating women. Daily ≈ 2550 kcal.
  AgeBand.lactating: const AkgTarget(
    ageBand: AgeBand.lactating,
    kcalTarget: 2550,
    proteinG: 80,
    fatG: 85,
    carbohydrateG: 385,
    fiberG: 37,
    ironMg: 18,
    calciumMg: 1200,
    ruleId: 'akg_lactating_v1',
    vitamins: <VitaminKey, double>{
      VitaminKey.a: 950,
      VitaminKey.c: 100,
      VitaminKey.d: 15,
      VitaminKey.b12: 2.8,
    },
  ),
};
