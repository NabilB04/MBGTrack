// MBGTrack — Root App widget.
//
// Owned by lib/bootstrap.dart. Reads the resolved AppConfig + GoRouter from
// providers and renders MaterialApp.router. Keeps responsibilities thin:
//   - theme wiring (light/dark via AppTheme)
//   - localization delegates (id_ID + en_US baseline)
//   - flavor banner in non-prod builds
//
// Per-feature MaterialApp customization (locale persistence, theme mode,
// onboarding gating) is wired via Settings + Auth in later phases.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/app/router/app_router.dart';
import 'package:mbgtrack/app/theme/app_theme.dart';
import 'package:mbgtrack/core/config/flavor.dart';
import 'package:mbgtrack/shared/presentation/providers/app_config_provider.dart';

class MbgTrackApp extends ConsumerWidget {
  const MbgTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,

      routerConfig: router,

      // Localization. Real ARB files live in /l10n; the generator emits
      // AppLocalizations into lib/l10n/generated/ at build time. Until ARBs
      // exist we still register the platform delegates so the date/number
      // formatters and Material widgets pick the right locale.
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      locale: const Locale('id', 'ID'),

      builder: (BuildContext context, Widget? child) {
        Widget content = child ?? const SizedBox.shrink();
        if (config.flavor != Flavor.prod) {
          content = _FlavorBanner(label: config.flavor.label, child: content);
        }
        return MediaQuery.withClampedTextScaling(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.5,
          child: content,
        );
      },
    );
  }
}

class _FlavorBanner extends StatelessWidget {
  const _FlavorBanner({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Banner(
        message: label,
        location: BannerLocation.topEnd,
        color: Theme.of(context).colorScheme.tertiary,
        child: child,
      ),
    );
  }
}
