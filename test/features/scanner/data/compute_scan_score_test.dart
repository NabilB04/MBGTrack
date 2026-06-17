// MBGTrack — ScanScore calculator tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_target.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/scanner/data/scoring/compute_scan_score.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_score.dart';

void main() {
  group('computeScanScore', () {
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

    test('excellent when every macro hits 100%+', () {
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
      final score = computeScanScore(profile: profile, target: target);
      expect(score.band, ScanScoreBand.excellent);
      expect(score.value, greaterThanOrEqualTo(90));
      expect(score.kcalAdequacyPct, greaterThanOrEqualTo(100));
    });

    test('good when macros land 75–89%', () {
      final profile = NutritionProfile(
        kcal: 522, // 87%
        proteinG: 17.4, // 87%
        fatG: 19, // 86%
        carbohydrateG: 80, // 89%
        fiberG: 7.2,
        ironMg: 3.6,
        calciumMg: 315,
        vitamins: const <VitaminKey, double>{
          VitaminKey.a: 180,
          VitaminKey.c: 16,
        },
      );
      final score = computeScanScore(profile: profile, target: target);
      expect(score.band, ScanScoreBand.good);
      expect(score.value, inInclusiveRange(75, 89));
    });

    test('needs improvement at 60–74%', () {
      final profile = NutritionProfile(
        kcal: 420, // 70%
        proteinG: 14, // 70% (above the 65% protein floor)
        fatG: 15, // 68%
        carbohydrateG: 65, // 72%
        fiberG: 5,
        ironMg: 2.8,
        calciumMg: 240,
      );
      final score = computeScanScore(profile: profile, target: target);
      expect(score.band, ScanScoreBand.needsImprovement);
      expect(score.value, inInclusiveRange(60, 74));
    });

    test('poor when below 60%', () {
      final profile = NutritionProfile(
        kcal: 480, // 80% (passes kcal hard floor)
        proteinG: 14, // 70% (passes protein hard floor)
        fatG: 9, // 41%
        carbohydrateG: 35, // 39%
        fiberG: 2,
        ironMg: 1,
        calciumMg: 80,
      );
      final score = computeScanScore(profile: profile, target: target);
      expect(score.band, ScanScoreBand.poor);
      expect(score.value, lessThan(60));
    });

    test('hard floor: kcal < 70% snaps to poor', () {
      final profile = NutritionProfile(
        kcal: 360, // 60%
        proteinG: 22,
        fatG: 24,
        carbohydrateG: 95,
        ironMg: 4,
        calciumMg: 360,
      );
      final score = computeScanScore(profile: profile, target: target);
      expect(score.band, ScanScoreBand.poor);
    });

    test('hard floor: protein < 65% snaps to poor', () {
      final profile = NutritionProfile(
        kcal: 600,
        proteinG: 12, // 60%
        fatG: 24,
        carbohydrateG: 95,
        ironMg: 4,
        calciumMg: 360,
      );
      final score = computeScanScore(profile: profile, target: target);
      expect(score.band, ScanScoreBand.poor);
    });

    test('over-target adequacy is capped at 130', () {
      final profile = NutritionProfile(
        kcal: 1500, // would be 250%
        proteinG: 80,
        fatG: 80,
        carbohydrateG: 250,
        ironMg: 50,
        calciumMg: 1500,
      );
      final score = computeScanScore(profile: profile, target: target);
      expect(score.kcalAdequacyPct, lessThanOrEqualTo(130));
      expect(score.proteinAdequacyPct, lessThanOrEqualTo(130));
    });

    test('modelVersion is stamped on the score', () {
      final profile = NutritionProfile(
        kcal: 620,
        proteinG: 22,
        fatG: 24,
        carbohydrateG: 95,
      );
      final score = computeScanScore(
        profile: profile,
        target: target,
        modelVersion: 'mbg-tflite-food-classifier-v0.1-test',
      );
      expect(score.modelVersion, 'mbg-tflite-food-classifier-v0.1-test');
    });
  });
}
