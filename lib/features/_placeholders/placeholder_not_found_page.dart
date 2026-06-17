// MBGTrack — Placeholder Not-Found page.
//
// Used by go_router's errorBuilder. Mirrors the look-and-feel of the splash
// so users get a consistent, branded fallback when a deep link is broken.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/app/theme/app_tokens.dart';

class PlaceholderNotFoundPage extends StatelessWidget {
  const PlaceholderNotFoundPage({required this.uri, super.key});

  final String uri;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline_rounded, size: 56),
              const SizedBox(height: AppSpacing.lg),
              Text(
                '404',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No route matches "$uri".',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: () => context.goNamed(AppRouteNames.splash),
                icon: const Icon(Icons.home_rounded),
                label: const Text('Go home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
