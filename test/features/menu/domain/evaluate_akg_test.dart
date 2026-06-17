// MBGTrack — AKG evaluator tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_target.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/menu/domain/usecases/evaluate_akg.dart';

void main() {
  group('evaluateAkg', () {
    const target = AkgTarget(
      ageBand: AgeBand.primary,
      kcalTarget: 600,
      proteinG: 20,
      fatG: 22,
      carbohydrateG: 90,
      fiberG: 8,
      ironMg: 4,
      calciumMg: 350,
      vitamins: <VitaminKey, double>{
        VitaminKey.a: 200,
        VitaminKey.c: 18,
      },
    );

    test('green when every macro hits 100%+', () {
      final profile = NutritionProfile(
        kcal: 620,
        proteinG: 22,
        fatG: 24,
        carbohydrateG: 95,
        fiberG: 9,
        ironMg: 4.4,
        calciumMg: 360,
        vitamins: const <VitaminKey, double>{
          VitaminKey.a: 220,
          VitaminKey.c: 22,
        },
      );

      final eval = evaluateAkg(profile: profile, target: target);
      expect(eval.indicator, AkgIndicator.green);
      expect(eval.score, greaterThanOrEqualTo(90));
      expect(eval.kcalAdequacyPct, greaterThanOrEqualTo(100));
      expect(eval.proteinAdequacyPct, greaterThanOrEqualTo(100));
    });

    test('yellow when macros land in the 75–89% band', () {
      // Macros at 86–88% of target with healthy micros — the macro blend
      // lands the score in the yellow band without tripping the
      // hard-floor red.
      final profile = NutritionProfile(
        kcal: 522, // 87%
        proteinG: 17.4, // 87%
        fatG: 19, // 86%
        carbohydrateG: 80, // 89%
        fiberG: 7.2, // 90%
        ironMg: 3.6, // 90%
        calciumMg: 315, // 90%
        vitamins: const <VitaminKey, double>{
          VitaminKey.a: 180, // 90%
          VitaminKey.c: 16, // 89%
        },
      );
      final eval = evaluateAkg(profile: profile, target: target);
      expect(eval.indicator, AkgIndicator.yellow);
      expect(eval.score, inInclusiveRange(75, 89));
      expect(eval.notes, isNotEmpty);
    });

    test('red when kcal hard floor is violated', () {
      final profile = NutritionProfile(
        kcal: 420, // 70% — below the 80% kcal floor
        proteinG: 22,
        fatG: 24,
        carbohydrateG: 95,
        fiberG: 9,
        ironMg: 4,
        calciumMg: 360,
      );
      final eval = evaluateAkg(profile: profile, target: target);
      expect(eval.indicator, AkgIndicator.red);
    });

    test('red when score < 75 even if floors pass', () {
      final profile = NutritionProfile(
        kcal: 510, // 85% (passes floor)
        proteinG: 16, // 80% (passes 75% floor)
        fatG: 12, // 55%
        carbohydrateG: 50, // 56%
        fiberG: 4,
        ironMg: 1.5, // 38%
        calciumMg: 150,
        vitamins: const <VitaminKey, double>{
          VitaminKey.a: 90,
          VitaminKey.c: 5,
        },
      );
      final eval = evaluateAkg(profile: profile, target: target);
      expect(eval.indicator, AkgIndicator.red);
      expect(eval.score, lessThan(75));
    });

    test('over-target adequacy is capped at 130', () {
      final profile = NutritionProfile(
        kcal: 1200, // would be 200% uncapped
        proteinG: 60,
        fatG: 60,
        carbohydrateG: 200,
        ironMg: 100,
        calciumMg: 1500,
      );
      final eval = evaluateAkg(profile: profile, target: target);
      expect(eval.kcalAdequacyPct, lessThanOrEqualTo(130));
      expect(eval.proteinAdequacyPct, lessThanOrEqualTo(130));
    });

    test('missing micronutrient values do not penalize the score', () {
      // Same profile twice; second time we drop calcium so the validator
      // can't measure it. Score should not decrease.
      final withCalcium = NutritionProfile(
        kcal: 620,
        proteinG: 22,
        fatG: 24,
        carbohydrateG: 95,
        fiberG: 9,
        ironMg: 4.4,
        calciumMg: 360,
      );
      final withoutCalcium = NutritionProfile(
        kcal: 620,
        proteinG: 22,
        fatG: 24,
        carbohydrateG: 95,
        fiberG: 9,
        ironMg: 4.4,
      );
      final a = evaluateAkg(profile: withCalcium, target: target);
      final b = evaluateAkg(profile: withoutCalcium, target: target);
      // Worst-micro is now driven by iron/fiber which are still present.
      expect(b.calciumAdequacyPct, isNull);
      expect(b.score, greaterThanOrEqualTo(a.score - 1));
    });
  });
}
