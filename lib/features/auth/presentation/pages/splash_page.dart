// MBGTrack — Splash page.
//
// First screen after bootstrap. Decides between:
//   - /auth/login if no session
//   - /home (or role-specific deep link) if a session exists
//
// The actual redirect is enforced by AuthGuard; this page only renders the
// brand mark + a thin loading shimmer while authStateProvider resolves its
// first emission. By design it is intentionally minimal: no role lookups,
// no Firestore reads — those happen inside the repository.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_state_provider.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Subscribe so the guard sees the latest auth state ASAP.
    ref.watch(authStateProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.restaurant_menu_rounded,
                size: 88,
                color: AppColors.primary,
                semanticLabel: 'MBGTrack logo',
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('MBGTrack', style: theme.textTheme.displayMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Makan Bergizi Gratis',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
