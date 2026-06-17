// MBGTrack — MenuAkgPage.
//
// Route target for `/menu/:id/akg`. Drills into the per-nutrient AKG
// breakdown for a single menu, surfacing the headline indicator, the
// adequacy bars (kcal / protein / fat / carbs / fiber / iron / calcium
// / vitamins), and the per-AKG-rule citation. Used by Nutritionists
// during menu approvals (architecture §6.3 Menu Planning & Nutrition).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';
import 'package:mbgtrack/features/menu/presentation/providers/menu_providers.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_compliance_breakdown.dart';
import 'package:mbgtrack/features/menu/presentation/widgets/akg_indicator_chip.dart';

class MenuAkgPage extends ConsumerWidget {
  const MenuAkgPage({required this.menuId, super.key});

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
      appBar: AppBar(title: const Text('Pemenuhan AKG')),
      body: SafeArea(
        child: async.when(
          data: (Menu menu) => _Body(menu: menu),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace _) => _ErrorState(
            error: error,
            onRetry: () => ref.refresh(menuByIdProvider(query).future),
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
    final eval = menu.akg;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        _Headline(menu: menu),
        const SizedBox(height: AppSpacing.lg),
        _ScoreBlock(score: eval.score, indicator: eval.indicator),
        const SizedBox(height: AppSpacing.lg),
        AkgComplianceBreakdown(evaluation: eval),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Aturan AKG',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Rule: ${eval.target.ruleId ?? '—'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Cohort: ${eval.target.ageBand.displayName}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (eval.target.regionCode != null)
                Text(
                  'Region override: ${eval.target.regionCode}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.menu});
  final Menu menu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          menu.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          '${menu.dateOps} · ${menu.ageBand.displayName}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ScoreBlock extends StatelessWidget {
  const _ScoreBlock({required this.score, required this.indicator});
  final double score;
  final AkgIndicator indicator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = akgPalette(indicator);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.fill,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: palette.border, width: 1),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: palette.dot.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              score.toStringAsFixed(0),
              style: theme.textTheme.titleLarge?.copyWith(
                color: palette.onFill,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  indicator.displayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: palette.onFill,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _description(indicator),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.onFill.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _description(AkgIndicator indicator) {
    switch (indicator) {
      case AkgIndicator.green:
        return 'Menu memenuhi target Angka Kecukupan Gizi.';
      case AkgIndicator.yellow:
        return 'Menu di bawah target. Tinjau komposisi sebelum disetujui.';
      case AkgIndicator.red:
        return 'Menu belum memenuhi AKG. Penyesuaian diperlukan.';
    }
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
              isNotFound
                  ? 'Menu tidak ditemukan'
                  : 'Tidak dapat memuat data AKG',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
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
