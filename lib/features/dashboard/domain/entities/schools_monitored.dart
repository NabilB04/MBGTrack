// MBGTrack — Schools Monitored card entity.
//
// Coverage view: how many schools the active scope is observing today,
// how many of those have already received meals, and how many are blocked
// for reconciliation issues (architecture §6.10 anomaly center).

import 'package:equatable/equatable.dart';

class SchoolsMonitored extends Equatable {
  const SchoolsMonitored({
    required this.totalSchools,
    required this.servedToday,
    required this.pendingToday,
    required this.blockedToday,
    required this.coveragePct,
  });

  final int totalSchools;
  final int servedToday;
  final int pendingToday;
  final int blockedToday;

  /// 0..100 coverage percentage (servedToday / totalSchools).
  final double coveragePct;

  @override
  List<Object?> get props => <Object?>[
        totalSchools,
        servedToday,
        pendingToday,
        blockedToday,
        coveragePct,
      ];
}
