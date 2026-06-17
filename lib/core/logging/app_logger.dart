// MBGTrack — App Logger.
//
// Thin wrapper around `package:logger` that lets us standardize log
// formatting and route fatal logs to Crashlytics. Crashlytics adapter is
// added in a later phase (architecture §13.2 observability).

import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._();

  static late Logger _logger;
  static bool _initialized = false;

  static void init({required String level}) {
    if (_initialized) return;
    _logger = Logger(
      level: _parseLevel(level),
      printer: PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 8,
        lineLength: 100,
        colors: true,
        printEmojis: false,
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      ),
    );
    _initialized = true;
  }

  static Level _parseLevel(String input) {
    switch (input.toLowerCase()) {
      case 'trace':
      case 'verbose':
        return Level.trace;
      case 'debug':
        return Level.debug;
      case 'info':
        return Level.info;
      case 'warning':
      case 'warn':
        return Level.warning;
      case 'error':
        return Level.error;
      case 'fatal':
        return Level.fatal;
      default:
        return Level.info;
    }
  }

  static void d(String message, {Map<String, Object?>? context}) {
    _ensure();
    _logger.d(_format(message, context));
  }

  static void i(String message, {Map<String, Object?>? context}) {
    _ensure();
    _logger.i(_format(message, context));
  }

  static void w(
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _ensure();
    _logger.w(_format(message, context), error: error, stackTrace: stackTrace);
  }

  static void e(
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _ensure();
    _logger.e(_format(message, context), error: error, stackTrace: stackTrace);
  }

  static String _format(String message, Map<String, Object?>? context) {
    if (context == null || context.isEmpty) return message;
    final pairs = context.entries
        .map((MapEntry<String, Object?> e) => '${e.key}=${e.value}')
        .join(' ');
    return '$message | $pairs';
  }

  static void _ensure() {
    if (_initialized) return;
    init(level: 'info');
  }
}
