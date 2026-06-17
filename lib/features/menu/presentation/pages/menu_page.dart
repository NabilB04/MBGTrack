// MBGTrack — Menu screen shell with daily / weekly / monthly tabs.
//
// One Scaffold owns the period switcher + the controller for the active
// period. Children for each tab are pure-data renderers that take a
// [MenuPlan] and produce their layout; this keeps the shell focused on
// loading / error / refresh handling.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/presentation/controllers/menu_controller.dart';
import 'package:mbgtrack/features/menu/presentation/pages/menu_daily_view.dart';
import 'package:mbgtrack/features/menu/presentation/pages/menu_monthly_view.dart';
import 'package:mbgtrack/features/menu/presentation/pages/menu_weekly_view.dart';
import 'package:mbgtrack/features/menu/presentation/providers/menu_providers.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_state_shell.dart';

class MenuPage extends ConsumerStatefulWidget {
  const MenuPage({super.key});

  @override
  ConsumerState<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<MenuPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late DateTime _reference;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _reference = DateTime.now();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  MenuPeriod _periodForIndex(int i) {
    switch (i) {
      case 0:
        return MenuPeriod.daily(_reference);
      case 1:
        return MenuPeriod.weekly(_reference);
      case 2:
      default:
        return MenuPeriod.monthly(_reference);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ref.watch(activeMenuScopeProvider);
    if (scope == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTextTabBarHeight + 8),
          child: Column(
            children: <Widget>[
              TabBar(
                controller: _tabs,
                tabs: const <Widget>[
                  Tab(text: 'Harian'),
                  Tab(text: 'Mingguan'),
                  Tab(text: 'Bulanan'),
                ],
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabs,
          children: <Widget>[
            _PeriodTab(
              key: const ValueKey<String>('menu-daily'),
              scope: scope,
              period: _periodForIndex(0),
              child: (BuildContext _, MenuPlan plan) =>
                  MenuDailyView(plan: plan, onChangeDate: _setReference),
            ),
            _PeriodTab(
              key: const ValueKey<String>('menu-weekly'),
              scope: scope,
              period: _periodForIndex(1),
              child: (BuildContext _, MenuPlan plan) => MenuWeeklyView(
                plan: plan,
                onChangeReference: _setReference,
                onOpenMenu: _openMenu,
              ),
            ),
            _PeriodTab(
              key: const ValueKey<String>('menu-monthly'),
              scope: scope,
              period: _periodForIndex(2),
              child: (BuildContext _, MenuPlan plan) => MenuMonthlyView(
                plan: plan,
                onChangeReference: _setReference,
                onOpenMenu: _openMenu,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setReference(DateTime next) {
    setState(() => _reference = next);
  }

  void _openMenu(String menuId) {
    context.goNamed(
      AppRouteNames.menuDetail,
      pathParameters: <String, String>{'id': menuId},
    );
  }
}

class _PeriodTab extends ConsumerWidget {
  const _PeriodTab({
    required this.scope,
    required this.period,
    required this.child,
    super.key,
  });

  final MenuScope scope;
  final MenuPeriod period;
  final Widget Function(BuildContext context, MenuPlan plan) child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = MenuPlanQuery(scope: scope, period: period);
    final async = ref.watch(menuControllerProvider(query));

    final snapshot = AsyncSnapshotLike<MenuPlan>(
      data: async.valueOrNull,
      error: async.hasError ? async.error : null,
      isLoading: async.isLoading,
    );

    return MenuStateShell(
      async: snapshot,
      onRetry: () async {
        await ref.read(menuControllerProvider(query).notifier).refresh();
      },
      builder: (BuildContext context, MenuPlan plan) =>
          Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child(context, plan)),
    );
  }
}
