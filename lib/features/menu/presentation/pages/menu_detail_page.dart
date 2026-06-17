// MBGTrack — MenuDetailPage.
//
// Route target for `/menu/:id`. Reads the menu via [menuByIdProvider]
// (single-doc fetch keyed by `(scope, menuId)`) so the page doesn't have
// to depend on whichever period stream is open. Once the data lands the
// layout matches the daily card body: hero + nutrition panel + per-meal
// item tiles + AKG breakdown summary, plus a CTA to the full AKG page.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';
import 'package:mbgtrack/features/menu/presentation/providers/menu_providers.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_compliance_breakdown.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_indicator_chip.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_hero_photo.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/menu_item_tile.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/nutrition_panel.dart';

class MenuDetailPage extends ConsumerWidget {
  const MenuDetailPage({required this.menuId, super.key});

  final String menuId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(activeMenuScopeProvider);
    if (scope == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final query = MenuByIdQuery(scope: scope, menuId: menuId);
    final async = ref.watch(menuByIdProvider(query));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Menu')),
      body: SafeArea(
        child: async.when(
          data: (Menu menu) => _Body(menu: menu),
          loading: () => const _LoadingState(),
          error: (Object error, StackTrace _) => _ErrorState(
            error: error,
            onRetry: () =>
                ref.refresh(menuByIdProvider(query).future),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.menu});
  final Menu menu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        MenuHeroPhoto(
          title: menu.title,
          indicator: menu.akg.indicator,
          photoUrl: menu.heroPhotoUrl,
          seed: menu.id,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          menu.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            AkgIndicatorChip(
              indicator: menu.akg.indicator,
              score: menu.akg.score,
            ),
            Text(
              '${menu.dateOps} · ${menu.ageBand.displayName}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Komposisi gizi (per porsi)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        NutritionPanel(profile: menu.totalNutrition),
        const SizedBox(height: AppSpacing.lg),
        for (final slot in menu.meals) ...<Widget>[
          Text(
            slot.kind.displayName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (int i = 0; i < slot.items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            MenuItemTile(item: slot.items[i]),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
        AkgComplianceBreakdown(evaluation: menu.akg),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: FilledButton.icon(
            onPressed: () => context.goNamed(
              AppRouteNames.menuAkg,
              pathParameters: <String, String>{'id': menu.id},
            ),
            icon: const Icon(Icons.assessment_outlined),
            label: const Text('Lihat detail AKG'),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (menu.allergenSummary.isNotEmpty) ...<Widget>[
          _AllergenStrip(allergens: menu.allergenSummary),
          const SizedBox(height: AppSpacing.lg),
        ],
        Center(
          child: Text(
            'Status: ${menu.status.displayName}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _AllergenStrip extends StatelessWidget {
  const _AllergenStrip({required this.allergens});
  final List<String> allergens;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Alergen pada menu ini',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  allergens.join(', '),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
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
      children: <Widget>[
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          height: 24,
          width: 220,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          height: 96,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      ],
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
    final isNotFound = error is MenuNotFoundFailure;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              isNotFound ? Icons.no_meals_outlined : Icons.error_outline,
              size: 56,
              color: isNotFound ? AppColors.textMuted : AppColors.danger,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isNotFound ? 'Menu tidak ditemukan' : 'Tidak dapat memuat menu',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              isNotFound
                  ? 'Menu mungkin sudah ditarik atau belum dipublikasikan.'
                  : 'Periksa koneksi Anda lalu coba lagi.',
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
