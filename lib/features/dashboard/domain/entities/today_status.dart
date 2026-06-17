// MBGTrack — Today's MBG Status card entity.
//
// Operational health of the current day's distribution within the scope:
// how many SPPGs / batches are on plan vs. running late vs. flagged.
// Designed to be read from `/aggregates/daily/{yyyyMMdd}/...` (architecture
// §7.2) so the client never aggregates raw collections.

import 'package:equatable/equatable.dart';

enum TodayStatusLevel {
  /// All meals on track or delivered.
  onTrack,

  /// Minor delays / partial issues; manager attention recommended.
  attention,

  /// SLA breach, fraud signal, or hygiene block; immediate action.
  critical,

  /// No data yet (cooking window not open, weekend / holiday).
  idle;

  bool get isActionable =>
      this == TodayStatusLevel.attention || this == TodayStatusLevel.critical;
}

class TodayStatus extends Equatable {
  const TodayStatus({
    required this.level,
    required this.headline,
    required this.dateOps,
    required this.plannedMeals,
    required this.deliveredMeals,
    required this.consumedMeals,
    required this.activeBatches,
    required this.completedBatches,
    required this.lastUpdatedAt,
  });

  final TodayStatusLevel level;

  /// Short human-readable summary for the card body
  /// (e.g. "Distribusi sesuai jadwal di 142 SPPG").
  final String headline;

  /// `dateOps` in YYYY-MM-DD form.
  final String dateOps;

  final int plannedMeals;
  final int deliveredMeals;
  final int consumedMeals;

  final int activeBatches;
  final int completedBatches;

  final DateTime lastUpdatedAt;

  /// 0..1 progress of distribution (delivered / planned).
  double get distributionProgress {
    if (plannedMeals == 0) return 0;
    return (deliveredMeals / plannedMeals).clamp(0.0, 1.0);
  }

  /// 0..1 consumption progress (consumed / delivered).
  double get consumptionProgress {
    if (deliveredMeals == 0) return 0;
    return (consumedMeals / deliveredMeals).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => <Object?>[
        level,
        headline,
        dateOps,
        plannedMeals,
        deliveredMeals,
        consumedMeals,
        activeBatches,
        completedBatches,
        lastUpdatedAt,
      ];
}
