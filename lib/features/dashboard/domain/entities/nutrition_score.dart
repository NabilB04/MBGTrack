// MBGTrack — Nutrition Score card entity.
//
// AKG (Angka Kecukupan Gizi) compliance roll-up — see architecture §6.3.
// Read from a pre-aggregated daily roll-up; the AI scanner phase wires the
// underlying scan-level scores into the aggregator.

import 'package:equatable/equatable.dart';

enum NutritionGrade {
  excellent, // ≥ 95
  good, //      ≥ 85
  fair, //      ≥ 70
  poor; //      < 70

  static NutritionGrade fromScore(double score) {
    if (score >= 95) return NutritionGrade.excellent;
    if (score >= 85) return NutritionGrade.good;
    if (score >= 70) return NutritionGrade.fair;
    return NutritionGrade.poor;
  }
}

class NutritionScore extends Equatable {
  const NutritionScore({
    required this.score,
    required this.grade,
    required this.kcalAdequacyPct,
    required this.proteinAdequacyPct,
    required this.ironAdequacyPct,
    required this.calciumAdequacyPct,
    required this.vitaminAAdequacyPct,
    required this.sampledScans,
    required this.deltaVsLastWeekPct,
  });

  /// Composite score 0..100.
  final double score;
  final NutritionGrade grade;

  // Per-nutrient adequacy (0..100 vs AKG target).
  final double kcalAdequacyPct;
  final double proteinAdequacyPct;
  final double ironAdequacyPct;
  final double calciumAdequacyPct;
  final double vitaminAAdequacyPct;

  /// Number of AI scans aggregated into this score.
  final int sampledScans;

  /// Movement vs prior 7-day window.
  final double deltaVsLastWeekPct;

  @override
  List<Object?> get props => <Object?>[
        score,
        grade,
        kcalAdequacyPct,
        proteinAdequacyPct,
        ironAdequacyPct,
        calciumAdequacyPct,
        vitaminAAdequacyPct,
        sampledScans,
        deltaVsLastWeekPct,
      ];
}
