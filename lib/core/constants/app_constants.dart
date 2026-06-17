// MBGTrack — App constants.
//
// Cross-cutting constant values that don't belong to any single feature.
// Anything tied to Firebase deployment lives in AppConfig instead.

abstract final class AppConstants {
  static const String appName = 'MBGTrack';

  /// Default locale (id_ID). Override-able via Settings (later phase).
  static const String defaultLanguageCode = 'id';
  static const String defaultCountryCode = 'ID';

  /// Outbox / sync defaults (architecture §13.2).
  static const Duration syncRetryInitialBackoff = Duration(seconds: 5);
  static const Duration syncRetryMaxBackoff = Duration(minutes: 30);
  static const int syncMaxAttempts = 12;

  /// Network defaults.
  static const Duration httpConnectTimeout = Duration(seconds: 15);
  static const Duration httpReceiveTimeout = Duration(seconds: 30);

  /// Image capture budget (architecture §13.2 — client tier).
  static const int imageMaxLongEdgePx = 1280;
  static const int imageJpegQuality = 80;

  /// Document size discipline (architecture §13.2).
  static const int firestoreDocSoftLimitBytes = 100 * 1024;
}
