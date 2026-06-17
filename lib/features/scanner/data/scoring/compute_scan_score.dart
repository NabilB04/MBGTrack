// MBGTrack — ScanScore calculator.
//
// Pure-Dart scoring of a [NutritionProfile] vs an [AkgTarget] producing
// a four-band [ScanScore] (excellent / good / needsImprovement / poor).
// Sister to `evaluate_akg.dart` in the menu feature, but the scanner
// surface uses different bands — the result page exposes a friendlier
// scale for kitchen staff than the AKG approval scale used by
// nutritionists.
//
// Algorithm (deterministic, no randomness):
//   1. Per-macro adequacy = covered / target * 100 (capped at 130).
//   2. Macro score = weighted average (kcal 30%, protein 35%, fat 15%,
//      carbohydrate 20%) — protein gets a slight boost since the MBG
//      program treats it as the highest-leverage macro
//      (architecture §6.3 menu approval workflow).
//   3. Macro score blended 90/10 with the worst micro adequacy when
//      micros are present.
//   4. Map to band:
//         score >= 90  -> excellent
//         75 <= score < 90  -> good
//         60 <= score < 75  -> needsImprovement
//         score < 60   -> poor
//      Hard floors snap to `poor` regardless: kcal < 70% or
//      protein < 65%.
//   5. Notes list every adequacy < 90% so the result page renders
//      bullet "X di bawah target" copy without recomputing the values.

import 'dart:math' as math;

import 'package:mbgtrack/features/menu/domain/entities/akg_target.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_score.dart';

const double _adequacyCap = 130;
const double _excellentThreshold = 90;
const double _goodThreshold = 75;
const double _needsImprovementThreshold = 60;
const double _kcalHardFloor = 70;
const double _proteinHardFloor = 65;

ScanScore computeScanScore({
  required NutritionProfile profile,
  required AkgTarget target,
  String? modelVersion,
}) {
  final kcalAdq = _adequacy(profile.kcal, target.kcalTarget);
  final proteinAdq = _adequacy(profile.proteinG, target.proteinG);
  final fatAdq = _adequacy(profile.fatG, target.fatG);
  final carbAdq = _adequacy(profile.carbohydrateG, target.carbohydrateG);
  final fiberAdq = _adequacyOpt(profile.fiberG, target.fiberG);
  final ironAdq = _adequacyOpt(profile.ironMg, target.ironMg);
  final calciumAdq = _adequacyOpt(profile.calciumMg, target.calciumMg);

  // Macro blend (sums to 1.0).
  final macroScore = (kcalAdq * 0.30) +
      (proteinAdq * 0.35) +
      (fatAdq * 0.15) +
      (carbAdq * 0.20);

  // Worst micronutrient penalty across the dimensions the target declares.
  final microScores = <double>[
    if (ironAdq != null) ironAdq,
    if (calciumAdq != null) calciumAdq,
    if (fiberAdq != null) fiberAdq,
    for (final MapEntry<VitaminKey, double> e in target.vitamins.entries)
      _adequacy(profile.vitamins[e.key] ?? 0, e.value),
  ];
  final microPenalty =
      microScores.isEmpty ? macroScore : microScores.reduce(math.min);

  final raw = (macroScore * 0.90) + (microPenalty * 0.10);
  final score = raw.clamp(0, 100).toDouble();

  // Notes for the result page.
  final notes = <String>[];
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

  // Hard floors clamp to poor regardless of score.
  ScanScoreBand band;
  if (kcalAdq < _kcalHardFloor || proteinAdq < _proteinHardFloor) {
    band = ScanScoreBand.poor;
  } else if (score >= _excellentThreshold) {
    band = ScanScoreBand.excellent;
  } else if (score >= _goodThreshold) {
    band = ScanScoreBand.good;
  } else if (score >= _needsImprovementThreshold) {
    band = ScanScoreBand.needsImprovement;
  } else {
    band = ScanScoreBand.poor;
  }

  return ScanScore(
    band: band,
    value: score,
    kcalAdequacyPct: kcalAdq,
    proteinAdequacyPct: proteinAdq,
    fatAdequacyPct: fatAdq,
    carbohydrateAdequacyPct: carbAdq,
    notes: notes,
    modelVersion: modelVersion,
  );
}

double _adequacy(double covered, double target) {
  if (target <= 0) return 0;
  final pct = (covered / target) * 100;
  return math.min(pct, _adequacyCap);
}

double? _adequacyOpt(double? covered, double? target) {
  if (covered == null) return null;
  if (target == null || target <= 0) return null;
  return _adequacy(covered, target);
}
