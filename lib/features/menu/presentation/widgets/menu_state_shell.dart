// MBGTrack — MenuStateShell.
//
// Shared async-state scaffold used by every menu screen (daily / weekly /
// monthly). Mirrors the dashboard's `home_dashboard_page.dart` story:
//   - hard failures (forbidden / not-found / AKG-rule-missing) replace
//     the body with a full-page empty / error state;
//   - soft failures keep the previous payload visible and show a
//     dismissible inline banner;
//   - loading paints a skeleton list when no previous payload exists.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';
import 'package:mbgtrack/features/menu/presentation/controllers/menu_controller.dart';

class MenuStateShell extends StatelessWidget {
  const MenuStateShell({
    required this.async,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  /// Live async state from the menu controller.
  final AsyncSnapshotLike<MenuPlan> async;

  /// Pull-to-refresh / retry hook.
  final Future<void> Function() onRetry;

  /// Builder invoked once a non-null [MenuPlan] is available.
  final Widget Function(BuildContext context, MenuPlan plan) builder;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRetry,
      child: switch (async) {
        AsyncSnapshotLike<MenuPlan>(:final MenuPlan? data, error: != null) =>
          _renderError(context, data, async.error!),
        AsyncSnapshotLike<MenuPlan>(:final MenuPlan? data, isLoading: true) =>
          _renderLoading(context, data),
        AsyncSnapshotLike<MenuPlan>(:final MenuPlan? data) when data != null =>
          builder(context, data),
        _ => const _LoadingState(),
      },
    );
  }

  Widget _renderError(BuildContext context, MenuPlan? prev, Object error) {
    if (prev != null && !isHardMenuFailure(error)) {
      return Column(
        children: <Widget>[
          _SoftErrorBanner(
            message: 'Gagal memperbarui menu terbaru.',
            onRetry: onRetry,
          ),
          Expanded(child: builder(context, prev)),
        ],
      );
    }
    return _ErrorState(error: error, onRetry: onRetry);
  }

  Widget _renderLoading(BuildContext context, MenuPlan? prev) {
    if (prev != null) return builder(context, prev);
    return const _LoadingState();
  }
}

/// Local replacement for `AsyncValue` exposing only the bits the shell
/// needs. The page-level widget converts `AsyncValue<MenuPlan>` into this
/// in one place so the shell stays free of riverpod imports.
class AsyncSnapshotLike<T> {
  const AsyncSnapshotLike({
    this.data,
    this.error,
    this.isLoading = false,
  });
  final T? data;
  final Object? error;
  final bool isLoading;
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
        _SkeletonCard(height: 120),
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
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        const SizedBox(height: AppSpacing.xxl),
        const Icon(Icons.error_outline, size: 56, color: AppColors.danger),
        const SizedBox(height: AppSpacing.md),
        Text(
          _title(error),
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
        Center(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ),
      ],
    );
  }

  String _title(Object error) {
    if (error is MenuScopeForbiddenFailure) {
      return 'Akses menu ditolak';
    }
    if (error is MenuNotFoundFailure) {
      return 'Belum ada menu';
    }
    if (error is AkgRuleMissingFailure) {
      return 'Aturan AKG belum tersedia';
    }
    return 'Tidak dapat memuat menu';
  }

  String _humanize(Object error) {
    if (error is MenuScopeForbiddenFailure) {
      return 'Peran Anda tidak diizinkan melihat menu pada lingkup ini.';
    }
    if (error is MenuNotFoundFailure) {
      return 'Belum ada menu yang dipublikasikan untuk periode ini.';
    }
    if (error is AkgRuleMissingFailure) {
      return 'Validator AKG belum dimuat. Coba muat ulang sebentar lagi.';
    }
    return 'Periksa koneksi Anda lalu coba lagi.';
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
            TextButton(onPressed: onRetry, child: const Text('Muat ulang')),
          ],
        ),
      ),
    );
  }
}
