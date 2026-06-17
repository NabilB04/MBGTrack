// MBGTrack — AKG evaluator.
//
// Pure-Dart scoring of a [NutritionProfile] against an [AkgTarget].
// Lives in the domain layer because:
//   - Phase 4 ships without Cloud Functions wired, so the client must be
//     able to score mock fixtures (and pre-validate drafts in Phase 5).
//   - In production the same scoring algorithm is mirrored in TypeScript
//     in `functions/`. Keeping a canonical Dart implementation here
//     prevents UI / server drift in the meantime (architecture §6.3).
//
// Algorithm (deterministic, no randomness):
//   1. Compute per-field adequacy = covered / target * 100.
//   2. Cap each adequacy at 130 so a wildly over-target field doesn't
//      mask a deficient one.
//   3. Score = weighted average of macro adequacies (kcal 30%, protein
//      30%, fat 15%, carb 15%) blended with the worst micronutrient ratio
//      (10% weight).
//   4. Map to indicator:
//         score >= 90  -> green
//         75 <= score < 90 -> yellow
//         score < 75   -> red
//      Hard floors: kcal < 80 or protein < 75 force red regardless of
//      score (a "passing" average can't compensate for a starvation
//      ration). Mirrors Permenkes guidance on minimum adequacy floors.

import 'dart:math' as math;

import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_target.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

const double _adequacyCap = 130;
const double _greenThreshold = 90;
const double _yellowThreshold = 75;
const double _kcalHardFloor = 80;
const double _proteinHardFloor = 75;

AkgEvaluation evaluateAkg({
  required NutritionProfile profile,
  required AkgTarget target,
}) {
  final notes = <String>[];

  final kcalAdq = _adequacy(profile.kcal, target.kcalTarget);
  final proteinAdq = _adequacy(profile.proteinG, target.proteinG);
  final fatAdq = _adequacy(profile.fatG, target.fatG);
  final carbAdq = _adequacy(profile.carbohydrateG, target.carbohydrateG);
  final fiberAdq = _adequacyOpt(profile.fiberG, target.fiberG);
  final ironAdq = _adequacyOpt(profile.ironMg, target.ironMg);
  final calciumAdq = _adequacyOpt(profile.calciumMg, target.calciumMg);

  // Per-vitamin adequacy. We only score vitamins that the target declares.
  final vitaminAdq = <VitaminKey, double>{};
  target.vitamins.forEach((VitaminKey key, double t) {
    final value = profile.vitamins[key] ?? 0;
    vitaminAdq[key] = _adequacy(value, t);
  });

  // Macro score (weighted average).
  final macroScore = (kcalAdq * 0.30) +
      (proteinAdq * 0.30) +
      (fatAdq * 0.15) +
      (carbAdq * 0.15);

  // Worst micronutrient adequacy across iron / calcium / vitamins. Missing
  // values don't penalize (we treat unmeasured as N/A, not zero).
  final microScores = <double>[
    if (ironAdq != null) ironAdq,
    if (calciumAdq != null) calciumAdq,
    if (fiberAdq != null) fiberAdq,
    ...vitaminAdq.values,
  ];
  final microPenalty = microScores.isEmpty
      ? macroScore
      : microScores.reduce(math.min);

  // Final score: 90% macro blend + 10% worst micro. Capped at 100.
  final rawScore = (macroScore * 0.90) + (microPenalty * 0.10);
  final score = rawScore.clamp(0, 100).toDouble();

  // Notes: surface deficits below 90% so the UI can list them.
  void noteIfShort(String label, double adq) {
    if (adq < 90) {
      notes.add('$label ${adq.toStringAsFixed(0)}% dari target');
    }
  }

  noteIfShort('Kalori', kcalAdq);
  noteIfShort('Protein', proteinAdq);
  noteIfShort('Lemak', fatAdq);
  noteIfShort('Karbohidrat', carbAdq);
  if (ironAdq != null) noteIfShort('Zat besi', ironAdq);
  if (calciumAdq != null) noteIfShort('Kalsium', calciumAdq);
  vitaminAdq.forEach((VitaminKey key, double v) {
    noteIfShort('Vitamin ${key.wire}', v);
  });

  // Indicator with hard floors.
  AkgIndicator indicator;
  if (kcalAdq < _kcalHardFloor || proteinAdq < _proteinHardFloor) {
    indicator = AkgIndicator.red;
  } else if (score >= _greenThreshold) {
    indicator = AkgIndicator.green;
  } else if (score >= _yellowThreshold) {
    indicator = AkgIndicator.yellow;
  } else {
    indicator = AkgIndicator.red;
  }

  return AkgEvaluation(
    indicator: indicator,
    score: score,
    kcalAdequacyPct: kcalAdq,
    proteinAdequacyPct: proteinAdq,
    fatAdequacyPct: fatAdq,
    carbohydrateAdequacyPct: carbAdq,
    fiberAdequacyPct: fiberAdq,
    ironAdequacyPct: ironAdq,
    calciumAdequacyPct: calciumAdq,
    vitaminAdequacyPct: vitaminAdq,
    target: target,
    profile: profile,
    notes: notes,
  );
}

double _adequacy(double covered, double target) {
  if (target <= 0) return 0;
  final pct = (covered / target) * 100;
  return math.min(pct, _adequacyCap);
}

double? _adequacyOpt(double? covered, double? target) {
  // Unmeasured covered value (e.g. calcium not on the food catalog row) is
  // treated as N/A, not 0%. Otherwise a missing field would yank the score
  // down even though the kitchen never had a chance to log it.
  if (covered == null) return null;
  if (target == null || target <= 0) return null;
  return _adequacy(covered, target);
}
