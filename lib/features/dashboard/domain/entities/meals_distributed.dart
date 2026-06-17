// MBGTrack — Total Meals Distributed card entity.

import 'package:equatable/equatable.dart';

class MealsDistributed extends Equatable {
  const MealsDistributed({
    required this.today,
    required this.weekToDate,
    required this.monthToDate,
    required this.yearToDate,
    required this.weeklyTrend,
    required this.deltaVsYesterdayPct,
  });

  final int today;
  final int weekToDate;
  final int monthToDate;
  final int yearToDate;

  /// Last 7 daily counts (oldest → newest). Used for the sparkline.
  final List<int> weeklyTrend;

  /// % change vs yesterday (-100..+inf). 5.0 means +5%.
  final double deltaVsYesterdayPct;

  bool get isUp => deltaVsYesterdayPct >= 0;

  @override
  List<Object?> get props => <Object?>[
        today,
        weekToDate,
        monthToDate,
        yearToDate,
        weeklyTrend,
        deltaVsYesterdayPct,
      ];
}
