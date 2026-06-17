// MBGTrack — AppConfig.
//
// Strongly-typed, per-flavor configuration. Resolved once at startup by
// bootstrap.dart and then injected via Riverpod (see appConfigProvider).
//
// IMPORTANT: this file holds non-secret config only. Secrets (API keys,
// signing keys, SSO client secrets) live in flavor-specific Firebase
// projects, GCP Secret Manager, or `--dart-define` injected at build time.

import 'package:flutter/foundation.dart';
import 'package:mbgtrack/core/config/flavor.dart';

@immutable
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.firebaseProjectId,
    required this.firebaseRegion,
    required this.functionsRegion,
    required this.storageBucket,
    required this.rtdbUrl,
    required this.govSsoBaseUrl,
    required this.useFirebaseEmulators,
    required this.emulatorHost,
    required this.minimumLogLevel,
    required this.featureFlagDefaults,
  });

  /// Build the canonical AppConfig for a given flavor.
  ///
  /// Project IDs and region match the deployment plan in
  /// plans/architecture.md §8.4 (data residency: asia-southeast2).
  factory AppConfig.of(Flavor flavor) {
    switch (flavor) {
      case Flavor.dev:
        return const AppConfig(
          flavor: Flavor.dev,
          appName: 'MBGTrack (Dev)',
          firebaseProjectId: 'mbgtrack-dev',
          firebaseRegion: 'asia-southeast2',
          functionsRegion: 'asia-southeast2',
          storageBucket: 'mbgtrack-dev.appspot.com',
          rtdbUrl:
              'https://mbgtrack-dev-default-rtdb.asia-southeast1.firebasedatabase.app',
          govSsoBaseUrl: 'https://sso-dev.bgn.go.id',
          useFirebaseEmulators: false,
          emulatorHost: 'localhost',
          minimumLogLevel: 'debug',
          featureFlagDefaults: <String, Object>{
            'ai_scanner_on_device': true,
            'lite_mode': false,
            'maps_provider': 'osm',
          },
        );
      case Flavor.staging:
        return const AppConfig(
          flavor: Flavor.staging,
          appName: 'MBGTrack (Staging)',
          firebaseProjectId: 'mbgtrack-staging',
          firebaseRegion: 'asia-southeast2',
          functionsRegion: 'asia-southeast2',
          storageBucket: 'mbgtrack-staging.appspot.com',
          rtdbUrl:
              'https://mbgtrack-staging-default-rtdb.asia-southeast1.firebasedatabase.app',
          govSsoBaseUrl: 'https://sso-staging.bgn.go.id',
          useFirebaseEmulators: false,
          emulatorHost: 'localhost',
          minimumLogLevel: 'info',
          featureFlagDefaults: <String, Object>{
            'ai_scanner_on_device': true,
            'lite_mode': false,
            'maps_provider': 'osm',
          },
        );
      case Flavor.prod:
        return const AppConfig(
          flavor: Flavor.prod,
          appName: 'MBGTrack',
          firebaseProjectId: 'mbgtrack-prod',
          firebaseRegion: 'asia-southeast2',
          functionsRegion: 'asia-southeast2',
          storageBucket: 'mbgtrack-prod.appspot.com',
          rtdbUrl:
              'https://mbgtrack-prod-default-rtdb.asia-southeast1.firebasedatabase.app',
          govSsoBaseUrl: 'https://sso.bgn.go.id',
          useFirebaseEmulators: false,
          emulatorHost: 'localhost',
          minimumLogLevel: 'warning',
          featureFlagDefaults: <String, Object>{
            'ai_scanner_on_device': true,
            'lite_mode': false,
            'maps_provider': 'osm',
          },
        );
    }
  }

  final Flavor flavor;
  final String appName;
  final String firebaseProjectId;
  final String firebaseRegion;
  final String functionsRegion;
  final String storageBucket;
  final String rtdbUrl;
  final String govSsoBaseUrl;
  final bool useFirebaseEmulators;
  final String emulatorHost;
  final String minimumLogLevel;
  final Map<String, Object> featureFlagDefaults;

  bool get isDev => flavor == Flavor.dev;
  bool get isStaging => flavor == Flavor.staging;
  bool get isProd => flavor == Flavor.prod;
}
