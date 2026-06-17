// MBGTrack — Flavor enum.
//
// Single source of truth for environment selection. Used by the three
// entrypoints (lib/main_dev.dart, lib/main_staging.dart, lib/main_prod.dart)
// and the AppConfig lookup (lib/core/config/app_config.dart).

enum Flavor {
  dev,
  staging,
  prod;

  /// Human-readable label, surfaced in the dev/staging app bar banner.
  String get label => switch (this) {
        Flavor.dev => 'DEV',
        Flavor.staging => 'STAGING',
        Flavor.prod => 'PROD',
      };

  /// Whether this flavor should display the debug banner / dev overlays.
  bool get isDebugBanner => this != Flavor.prod;

  /// Whether Crashlytics + Performance + Analytics should be enabled.
  /// Per architecture §13.2 these are on for staging/prod and disabled in
  /// dev to keep noisy local crashes out of the production dashboards.
  bool get telemetryEnabled => this != Flavor.dev;

  /// Whether App Check enforcement should be expected. Dev allows the
  /// debug provider; staging/prod require Play Integrity / DeviceCheck.
  bool get enforceAppCheck => this != Flavor.dev;
}
