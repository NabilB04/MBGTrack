// MBGTrack — Per-role dashboard layouts.
//
// Each role lands on the same HomeDashboardPage; the page asks this layout
// resolver which cards to render, in what order, and at what visual weight.
// Centralizing the picker here means the page widget stays role-agnostic
// and the per-role lenses (architecture §2) live as pure data — easy to
// adjust and audit.
//
// All concrete layouts read the same DashboardSummary aggregate; null
// slots are simply skipped, so a role-specific page that doesn't subscribe
// to a card's data won't try to render an empty state.

import 'package:flutter/material.dart';

import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/active_incident_card.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/ai_insight_card.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/meals_distributed_card.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/nutrition_score_card.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/schools_monitored_card.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/today_status_card.dart';

/// One slot inside a role layout. Holds the widget plus a hint about how
/// much horizontal real-estate it should claim on wide layouts (12-col
/// virtual grid).
class DashboardSlot {
  const DashboardSlot({required this.child, this.span = 12});
  final Widget child;
  final int span; // 1..12
}

/// Builds the ordered list of slots a given role should see. The page
/// is responsible for laying them out (single column on phones, grid on
/// tablets/desktop).
List<DashboardSlot> buildDashboardLayout({
  required DashboardScope scope,
  required DashboardSummary summary,
  void Function(String route)? onAction,
}) {
  switch (scope.role) {
    case UserRole.superAdmin:
      return _superAdminLayout(summary, onAction);
    case UserRole.regionalAdmin:
      return _regionalAdminLayout(summary, onAction);
    case UserRole.sppgManager:
      return _sppgManagerLayout(summary, onAction);
    case UserRole.nutritionist:
      return _nutritionistLayout(summary, onAction);
    case UserRole.kitchenStaff:
    case UserRole.logistics:
      return _operationsLayout(summary);
    case UserRole.vendor:
      return _vendorLayout(summary, onAction);
    case UserRole.schoolCoordinator:
      return _schoolCoordinatorLayout(summary, onAction);
    case UserRole.parent:
      return _parentLayout(summary, onAction);
    case UserRole.auditor:
      return _auditorLayout(summary);
  }
}

// ---------------------------------------------------------------------------
// Layouts
// ---------------------------------------------------------------------------

List<DashboardSlot> _superAdminLayout(
  DashboardSummary s,
  void Function(String route)? onAction,
) {
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 6),
    if (s.schoolsMonitored != null)
      DashboardSlot(child: SchoolsMonitoredCard(data: s.schoolsMonitored!), span: 6),
    if (s.nutritionScore != null)
      DashboardSlot(child: NutritionScoreCard(score: s.nutritionScore!), span: 6),
    if (s.activeIncident != null)
      DashboardSlot(child: ActiveIncidentCard(incident: s.activeIncident!), span: 6),
    if (s.aiInsight != null)
      DashboardSlot(
        child: AiInsightCard(insight: s.aiInsight!, onAction: onAction),
        span: 12,
      ),
  ];
}

List<DashboardSlot> _regionalAdminLayout(
  DashboardSummary s,
  void Function(String route)? onAction,
) {
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.schoolsMonitored != null)
      DashboardSlot(child: SchoolsMonitoredCard(data: s.schoolsMonitored!), span: 6),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 6),
    if (s.activeIncident != null)
      DashboardSlot(child: ActiveIncidentCard(incident: s.activeIncident!), span: 6),
    if (s.nutritionScore != null)
      DashboardSlot(child: NutritionScoreCard(score: s.nutritionScore!), span: 6),
    if (s.aiInsight != null)
      DashboardSlot(
        child: AiInsightCard(insight: s.aiInsight!, onAction: onAction),
        span: 12,
      ),
  ];
}

List<DashboardSlot> _sppgManagerLayout(
  DashboardSummary s,
  void Function(String route)? onAction,
) {
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.activeIncident != null)
      DashboardSlot(child: ActiveIncidentCard(incident: s.activeIncident!), span: 6),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 6),
    if (s.nutritionScore != null)
      DashboardSlot(child: NutritionScoreCard(score: s.nutritionScore!), span: 6),
    if (s.schoolsMonitored != null)
      DashboardSlot(child: SchoolsMonitoredCard(data: s.schoolsMonitored!), span: 6),
    if (s.aiInsight != null)
      DashboardSlot(
        child: AiInsightCard(insight: s.aiInsight!, onAction: onAction),
        span: 12,
      ),
  ];
}

List<DashboardSlot> _nutritionistLayout(
  DashboardSummary s,
  void Function(String route)? onAction,
) {
  // Nutritionists prioritize the score card; ops counters come last.
  return <DashboardSlot>[
    if (s.nutritionScore != null)
      DashboardSlot(child: NutritionScoreCard(score: s.nutritionScore!), span: 12),
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 6),
    if (s.activeIncident != null)
      DashboardSlot(child: ActiveIncidentCard(incident: s.activeIncident!), span: 6),
    if (s.aiInsight != null)
      DashboardSlot(
        child: AiInsightCard(insight: s.aiInsight!, onAction: onAction),
        span: 12,
      ),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 12),
  ];
}

List<DashboardSlot> _operationsLayout(DashboardSummary s) {
  // Kitchen / logistics: status + counters; no AI / nutrition.
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 12),
    if (s.activeIncident != null)
      DashboardSlot(child: ActiveIncidentCard(incident: s.activeIncident!), span: 12),
  ];
}

List<DashboardSlot> _vendorLayout(
  DashboardSummary s,
  void Function(String route)? onAction,
) {
  // Vendors see the SPPG's distribution counters (they need to gauge
  // demand) and status, but no incidents or AI insight (those are
  // operationally internal — architecture §2 row 10).
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 12),
  ];
}

List<DashboardSlot> _schoolCoordinatorLayout(
  DashboardSummary s,
  void Function(String route)? onAction,
) {
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.activeIncident != null)
      DashboardSlot(child: ActiveIncidentCard(incident: s.activeIncident!), span: 12),
    if (s.nutritionScore != null)
      DashboardSlot(child: NutritionScoreCard(score: s.nutritionScore!), span: 12),
    if (s.aiInsight != null)
      DashboardSlot(
        child: AiInsightCard(insight: s.aiInsight!, onAction: onAction),
        span: 12,
      ),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 12),
  ];
}

List<DashboardSlot> _parentLayout(
  DashboardSummary s,
  void Function(String route)? onAction,
) {
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.nutritionScore != null)
      DashboardSlot(child: NutritionScoreCard(score: s.nutritionScore!), span: 12),
    if (s.aiInsight != null)
      DashboardSlot(
        child: AiInsightCard(insight: s.aiInsight!, onAction: onAction),
        span: 12,
      ),
  ];
}

List<DashboardSlot> _auditorLayout(DashboardSummary s) {
  // Auditors get the read-only KPI bundle (no AI insight, no CTA).
  return <DashboardSlot>[
    if (s.todayStatus != null)
      DashboardSlot(child: TodayStatusCard(status: s.todayStatus!), span: 12),
    if (s.mealsDistributed != null)
      DashboardSlot(child: MealsDistributedCard(data: s.mealsDistributed!), span: 6),
    if (s.schoolsMonitored != null)
      DashboardSlot(child: SchoolsMonitoredCard(data: s.schoolsMonitored!), span: 6),
    if (s.nutritionScore != null)
      DashboardSlot(child: NutritionScoreCard(score: s.nutritionScore!), span: 6),
    if (s.activeIncident != null)
      DashboardSlot(child: ActiveIncidentCard(incident: s.activeIncident!), span: 6),
  ];
}
