// MBGTrack — DashboardSummary aggregate.
//
// Composite payload returned by the dashboard repository. A single read
// hydrates every card the role-specific page is allowed to see; widgets
// that the active role cannot consume are simply `null` and the page
// hides their slots (architecture §6.10 — read-optimized projections).

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/dashboard/domain/entities/active_incident.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/ai_insight.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/meals_distributed.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/nutrition_score.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/schools_monitored.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/today_status.dart';

class DashboardSummary extends Equatable {
  const DashboardSummary({
    required this.scope,
    required this.refreshedAt,
    this.todayStatus,
    this.mealsDistributed,
    this.schoolsMonitored,
    this.nutritionScore,
    this.activeIncident,
    this.aiInsight,
  });

  final DashboardScope scope;
  final DateTime refreshedAt;

  final TodayStatus? todayStatus;
  final MealsDistributed? mealsDistributed;
  final SchoolsMonitored? schoolsMonitored;
  final NutritionScore? nutritionScore;
  final ActiveIncident? activeIncident;
  final AiInsight? aiInsight;

  bool get isEmpty =>
      todayStatus == null &&
      mealsDistributed == null &&
      schoolsMonitored == null &&
      nutritionScore == null &&
      activeIncident == null &&
      aiInsight == null;

  @override
  List<Object?> get props => <Object?>[
        scope,
        refreshedAt,
        todayStatus,
        mealsDistributed,
        schoolsMonitored,
        nutritionScore,
        activeIncident,
        aiInsight,
      ];
}
