// MBGTrack — Per-role dashboard page entry points.
//
// Phase 3 ships a single composite HomeDashboardPage that auto-adapts to
// the active session's role (via buildDashboardLayout). These thin
// wrappers exist so per-role customizations introduced in later phases
// (extra filters, role-only CTAs, deeper drill-downs) have a stable file
// to land in without disturbing the shared home page.
//
// The router currently points every role to HomeDashboardPage; once a
// role grows enough surface area to warrant a dedicated page, swap the
// route binding to the wrapper here.

import 'package:flutter/widgets.dart';

import 'package:mbgtrack/features/dashboard/presentation/pages/home_dashboard_page.dart';

class SuperAdminDashboardPage extends StatelessWidget {
  const SuperAdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => const HomeDashboardPage();
}

class RegionalAdminDashboardPage extends StatelessWidget {
  const RegionalAdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => const HomeDashboardPage();
}

class SppgManagerDashboardPage extends StatelessWidget {
  const SppgManagerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => const HomeDashboardPage();
}

class SchoolCoordinatorDashboardPage extends StatelessWidget {
  const SchoolCoordinatorDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => const HomeDashboardPage();
}

class ParentDashboardPage extends StatelessWidget {
  const ParentDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => const HomeDashboardPage();
}
