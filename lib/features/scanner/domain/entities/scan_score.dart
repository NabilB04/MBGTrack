// MBGTrack — AI Food Scanner: ScanScore (overall classification).
//
// Top-level four-band classification of a meal scan. This is the
// headline the kitchen / nutritionist sees right after the AI returns,
// derived from the per-portion [NutritionProfile] vs the AKG target for
// the active beneficiary cohort. Mirrors the "Excellent / Good / Needs
// Improvement / Poor" scale called out in Phase 5's brief and aligns with
// architecture §12.5 (AKG compliance scoring).
//
// Scoring bands (computed in `compute_scan_score.dart`):
//   score >= 90  -> excellent
//   75 <= score < 90  -> good
//   60 <= score < 75  -> needsImprovement
//   score < 60   -> poor
//
// Hard floors (kcal < 70% or protein < 65% of target) snap the score to
// `poor` regardless of average — the program treats starvation rations
// as a hard stop the way architecture §12.7 treats fraud heuristics.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

enum ScanScoreBand {
  excellent,
  good,
  needsImprovement,
  poor;

  /// Stable wire string for Firestore storage.
  String get wire {
    switch (this) {
      case ScanScoreBand.excellent:
        return 'excellent';
      case ScanScoreBand.good:
        return 'good';
      case ScanScoreBand.needsImprovement:
        return 'needs_improvement';
      case ScanScoreBand.poor:
        return 'poor';
    }
  }

  static ScanScoreBand? fromWire(String? wire) {
    switch (wire) {
      case 'excellent':
        return ScanScoreBand.excellent;
      case 'good':
        return ScanScoreBand.good;
      case 'needs_improvement':
        return ScanScoreBand.needsImprovement;
      case 'poor':
        return ScanScoreBand.poor;
      default:
        return null;
    }
  }

  /// Indonesian label shown on the scan-result page.
  String get displayName {
    switch (this) {
      case ScanScoreBand.excellent:
        return 'Sangat Baik';
      case ScanScoreBand.good:
        return 'Baik';
      case ScanScoreBand.needsImprovement:
        return 'Perlu Perbaikan';
      case ScanScoreBand.poor:
        return 'Kurang';
    }
  }

  /// Short copy explaining the band, used as the result page subtitle.
  String get description {
    switch (this) {
      case ScanScoreBand.excellent:
        return 'Komposisi gizi memenuhi atau melampaui target AKG.';
      case ScanScoreBand.good:
        return 'Sebagian besar target tercapai; minor adjustment opsional.';
      case ScanScoreBand.needsImprovement:
        return 'Beberapa nilai gizi di bawah target. Tinjau porsi lauk.';
      case ScanScoreBand.poor:
        return 'Komposisi belum memenuhi AKG. Sesuaikan menu atau porsi.';
    }
  }
}

/// Detailed scoring output. The band is the headline; the field
/// adequacies feed the result page's per-macro bars.
class ScanScore extends Equatable {
  const ScanScore({
    required this.band,
    required this.value,
    required this.kcalAdequacyPct,
    required this.proteinAdequacyPct,
    required this.fatAdequacyPct,
    required this.carbohydrateAdequacyPct,
    required this.notes,
    this.modelVersion,
  });

  /// Excellent / good / needs improvement / poor.
  final ScanScoreBand band;

  /// Underlying numeric score (0..100). Useful when comparing two
  /// "good" scans at a glance, and also stamped into the audit event.
  final double value;

  /// Per-macro adequacy (covered / target * 100, capped at 130).
  final double kcalAdequacyPct;
  final double proteinAdequacyPct;
  final double fatAdequacyPct;
  final double carbohydrateAdequacyPct;

  /// Free-text notes such as "protein 12% di bawah target". Surfaced in
  /// the result page bullet list.
  final List<String> notes;

  /// Stamped on every scan per architecture §12.6 (drift / versioning).
  final String? modelVersion;

  @override
  List<Object?> get props => <Object?>[
        band,
        value,
        kcalAdequacyPct,
        proteinAdequacyPct,
        fatAdequacyPct,
        carbohydrateAdequacyPct,
        notes,
        modelVersion,
      ];
}

/// Convenience: total nutrition + score frequently flow together.
class ScoredNutrition extends Equatable {
  const ScoredNutrition({required this.profile, required this.score});

  final NutritionProfile profile;
  final ScanScore score;

  @override
  List<Object?> get props => <Object?>[profile, score];
}
