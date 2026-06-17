// MBGTrack — AKG indicator.
//
// Output of the AKG validator: a green / yellow / red traffic-light
// classification of how well a [NutritionProfile] matches an [AkgTarget].
// This is what the UI surfaces on every menu card and the dedicated AKG
// detail page (architecture §6.3 + route /menu/:id/akg in §5.3).
//
// Scoring rules (see [evaluateAkg] in `evaluate_akg.dart`):
//   - score >= 90  -> green    (compliant)
//   - 75 <= score < 90 -> yellow (review recommended)
//   - score < 75   -> red      (non-compliant)
//
// The score itself is a weighted geometric blend of kcal + protein
// adequacies plus the worst micronutrient ratio so a single missing
// vitamin pulls the indicator down even if macros look fine.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/akg_target.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

enum AkgIndicator {
  /// Meets the AKG floor — safe to publish / serve.
  green,

  /// Within tolerance but worth a nutritionist review.
  yellow,

  /// Off-target. Blocks the approval workflow until the menu is amended.
  red;

  /// Stable wire string for Firestore storage.
  String get wire {
    switch (this) {
      case AkgIndicator.green:
        return 'green';
      case AkgIndicator.yellow:
        return 'yellow';
      case AkgIndicator.red:
        return 'red';
    }
  }

  static AkgIndicator? fromWire(String? wire) {
    switch (wire) {
      case 'green':
        return AkgIndicator.green;
      case 'yellow':
        return AkgIndicator.yellow;
      case 'red':
        return AkgIndicator.red;
      default:
        return null;
    }
  }

  /// Indonesian display label.
  String get displayName {
    switch (this) {
      case AkgIndicator.green:
        return 'Memenuhi AKG';
      case AkgIndicator.yellow:
        return 'Perlu Tinjau';
      case AkgIndicator.red:
        return 'Belum Memenuhi';
    }
  }
}

/// Detailed evaluation result. The indicator is the headline; the field
/// adequacies let the AKG detail page render bar-per-nutrient breakdowns.
class AkgEvaluation extends Equatable {
  const AkgEvaluation({
    required this.indicator,
    required this.score,
    required this.kcalAdequacyPct,
    required this.proteinAdequacyPct,
    required this.fatAdequacyPct,
    required this.carbohydrateAdequacyPct,
    required this.target,
    required this.profile,
    this.fiberAdequacyPct,
    this.ironAdequacyPct,
    this.calciumAdequacyPct,
    this.vitaminAdequacyPct = const <VitaminKey, double>{},
    this.notes = const <String>[],
  });

  /// Green / yellow / red headline.
  final AkgIndicator indicator;

  /// 0..100 weighted score behind the indicator. Useful when comparing
  /// two yellow menus at a glance.
  final double score;

  /// Per-field adequacy (covered / target * 100).
  final double kcalAdequacyPct;
  final double proteinAdequacyPct;
  final double fatAdequacyPct;
  final double carbohydrateAdequacyPct;
  final double? fiberAdequacyPct;
  final double? ironAdequacyPct;
  final double? calciumAdequacyPct;

  /// Per-vitamin adequacy.
  final Map<VitaminKey, double> vitaminAdequacyPct;

  /// Source target + profile so the UI can show "X kcal of Y target".
  final AkgTarget target;
  final NutritionProfile profile;

  /// Human-readable explanations attached during scoring (e.g. "protein
  /// 12% di bawah target"). Populated by `evaluate_akg.dart`.
  final List<String> notes;

  @override
  List<Object?> get props => <Object?>[
        indicator,
        score,
        kcalAdequacyPct,
        proteinAdequacyPct,
        fatAdequacyPct,
        carbohydrateAdequacyPct,
        fiberAdequacyPct,
        ironAdequacyPct,
        calciumAdequacyPct,
        vitaminAdequacyPct,
        target,
        profile,
        notes,
      ];
}
