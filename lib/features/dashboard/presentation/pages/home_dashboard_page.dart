// MBGTrack — HomeDashboardPage.
//
// Single composite home for every authenticated role. Reads:
//   - the active session (for the AppBar greeting + scope resolution);
//   - the active DashboardScope (resolved from session);
//   - the dashboardController family (live stream + refresh action).
//
// The page does not branch on the role itself — it asks
// `buildDashboardLayout` for an ordered list of slots and lays them out
// adaptively (single column on phones, 12-col grid on wider screens).
//
// Failure handling:
//   - Hard failures (forbidden / projection missing) replace the body with
//     a full-page empty state.
//   - Soft failures (network / unknown) keep the previous payload visible
//     and show a dismissible inline banner so the user isn't blocked.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbgtrack/app/router/routes.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/auth/presentation/controllers/session_controller.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:mbgtrack/features/dashboard/presentation/layouts/role_dashboard_layout.dart';
import 'package:mbgtrack/features/dashboard/presentation/providers/dashboard_providers.dart';

class HomeDashboardPage extends ConsumerWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(currentSessionProvider);
    final scope = ref.watch(activeDashboardScopeProvider);

    // Defensive: if the guard somehow let us through without a session,
    // bounce to the splash so the splash redirector decides what to do.
    if (session == null || scope == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final summaryAsync = ref.watch(dashboardControllerProvider(scope));

   return Scaffold(
        appBar: _DashboardAppBar(
          displayName: session.user.displayName,
          roleLabel: session.role.displayName,
        ),
        bottomNavigationBar: const _DashboardQuickNav(),
        body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(dashboardControllerProvider(scope).notifier).refresh();
          },
          child: summaryAsync.when(
            data: (DashboardSummary summary) =>
                _DashboardBody(scope: scope, summary: summary),
            error: (Object error, StackTrace stack) {
              // If we have a previous payload, keep showing it with a
              // soft banner; otherwise render the hard empty state.
              final prev = summaryAsync.valueOrNull;
              if (prev != null && !isHardDashboardFailure(error)) {
                return Column(
                  children: <Widget>[
                    _SoftErrorBanner(
                      message: 'Gagal memperbarui data terbaru.',
                      onRetry: () async {
                        await ref
                            .read(dashboardControllerProvider(scope).notifier)
                            .refresh();
                      },
                    ),
                    Expanded(child: _DashboardBody(scope: scope, summary: prev)),
                  ],
                );
              }
              return _ErrorState(error: error, onRetry: () async {
                await ref
                    .read(dashboardControllerProvider(scope).notifier)
                    .refresh();
              });
            },
            loading: () {
              final prev = summaryAsync.valueOrNull;
              if (prev != null) {
                return _DashboardBody(scope: scope, summary: prev);
              }
              return const _LoadingState();
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppBar
// ---------------------------------------------------------------------------

class _DashboardAppBar extends ConsumerWidget
    implements PreferredSizeWidget {
  const _DashboardAppBar({required this.displayName, required this.roleLabel});

  final String displayName;
  final String roleLabel;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 24);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return AppBar(
      titleSpacing: AppSpacing.lg,
      toolbarHeight: kToolbarHeight + 24,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            'Halo, $displayName',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            roleLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: <Widget>[
        IconButton(
          tooltip: 'Sinkronisasi',
          onPressed: () {},
          icon: const Icon(Icons.cloud_sync_outlined),
        ),
        PopupMenuButton<_AppBarAction>(
          tooltip: 'Akun',
          icon: const Icon(Icons.account_circle_outlined),
          onSelected: (_AppBarAction action) async {
            switch (action) {
              case _AppBarAction.signOut:
                await ref.read(sessionControllerProvider.notifier).signOut();
            }
          },
          itemBuilder: (BuildContext context) =>
              const <PopupMenuEntry<_AppBarAction>>[
            PopupMenuItem<_AppBarAction>(
              value: _AppBarAction.signOut,
              child: ListTile(
                leading: Icon(Icons.logout),
                title: Text('Keluar'),
              ),
            ),
          ],
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}

enum _AppBarAction { signOut }

class _DashboardQuickNav extends StatelessWidget {
  const _DashboardQuickNav();

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: 0,
      onDestinationSelected: (int index) {
        switch (index) {
          case 0:
            context.go(AppRoutes.home);
          case 1:
            context.go(AppRoutes.menu);
          case 2:
            context.go(AppRoutes.cookingScan);
        }
      },
      destinations: const <NavigationDestination>[
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.restaurant_menu_outlined),
          selectedIcon: Icon(Icons.restaurant_menu),
          label: 'Menu',
        ),
        NavigationDestination(
          icon: Icon(Icons.camera_alt_outlined),
          selectedIcon: Icon(Icons.camera_alt),
          label: 'Scanner',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Body
// ---------------------------------------------------------------------------

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.scope, required this.summary});

  final DashboardScope scope;
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width = constraints.maxWidth;
        final isWide = width >= AppBreakpoints.tablet;
        final slots = buildDashboardLayout(
          scope: scope,
          summary: summary,
          onAction: (String route) {
            // Try to navigate via go_router named route. If the route is
            // not registered yet (Phase 3 has only auth + home wired) we
            // silently ignore — the AI card's CTA is non-blocking.
            try {
              GoRouter.of(context).goNamed(route);
            } on Exception {
              // No-op: the page is the source of truth, not the CTA.
            }
          },
        );

        if (slots.isEmpty) {
          return const _EmptyState();
        }

        if (!isWide) {
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: slots.length + 1, // +1 for the footer
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              if (index == slots.length) return _RefreshedFooter(at: summary.refreshedAt);
              return slots[index].child;
            },
          );
        }

        // Wide layout: 12-column grid, slots claim their declared span.
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Grid(slots: slots, totalWidth: width - AppSpacing.xl * 2),
              const SizedBox(height: AppSpacing.lg),
              _RefreshedFooter(at: summary.refreshedAt),
            ],
          ),
        );
      },
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.slots, required this.totalWidth});
  final List<DashboardSlot> slots;
  final double totalWidth;

  @override
  Widget build(BuildContext context) {
    const int columns = 12;
    const double gap = AppSpacing.md;
    final colWidth = (totalWidth - gap * (columns - 1)) / columns;

    final rows = <List<DashboardSlot>>[];
    var current = <DashboardSlot>[];
    var used = 0;
    for (final DashboardSlot slot in slots) {
      final span = slot.span.clamp(1, columns);
      if (used + span > columns) {
        rows.add(current);
        current = <DashboardSlot>[];
        used = 0;
      }
      current.add(DashboardSlot(child: slot.child, span: span));
      used += span;
    }
    if (current.isNotEmpty) rows.add(current);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: gap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int j = 0; j < rows[i].length; j++) ...<Widget>[
                if (j > 0) const SizedBox(width: gap),
                SizedBox(
                  width: colWidth * rows[i][j].span + gap * (rows[i][j].span - 1),
                  child: rows[i][j].child,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _RefreshedFooter extends StatelessWidget {
  const _RefreshedFooter({required this.at});
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Center(
        child: Text(
          'Diperbarui $hh:$mm',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty / loading / error states
// ---------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.dashboard_outlined, size: 56, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Belum ada data dasbor untuk peran Anda',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Hubungi administrator jika menurut Anda ini tidak benar.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      physics: const AlwaysScrollableScrollPhysics(),
      children: const <Widget>[
        _SkeletonCard(height: 220),
        SizedBox(height: AppSpacing.md),
        _SkeletonCard(height: 180),
        SizedBox(height: AppSpacing.md),
        _SkeletonCard(height: 180),
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});
  final Object error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.error_outline, size: 56, color: AppColors.danger),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Tidak dapat memuat dasbor',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _humanize(error),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftErrorBanner extends StatelessWidget {
  const _SoftErrorBanner({required this.message, required this.onRetry});
  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.warning.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.cloud_off, size: 18, color: AppColors.warning),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: const Text('Muat ulang'),
            ),
          ],
        ),
      ),
    );
  }
}

String _humanize(Object error) {
  // Phase 3 mock surface: keep this simple. Phase 5+ maps known Failure
  // subclasses to localized copy.
  return 'Terjadi kesalahan saat memuat data dasbor. '
      'Periksa koneksi Anda lalu coba lagi.';
}
