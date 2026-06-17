// MBGTrack — Riverpod ProviderObserver.
//
// Active in debug builds only (wired in lib/bootstrap.dart). Useful when
// triaging state transitions in the inspector. In staging/prod, observability
// is delegated to Crashlytics + custom analytics events instead.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbgtrack/core/logging/app_logger.dart';

class AppProviderObserver extends ProviderObserver {
  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) {
    AppLogger.d(
      'Provider added',
      context: <String, Object?>{
        'provider': provider.name ?? provider.runtimeType,
        'value': _summarize(value),
      },
    );
  }

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    AppLogger.d(
      'Provider updated',
      context: <String, Object?>{
        'provider': provider.name ?? provider.runtimeType,
        'newValue': _summarize(newValue),
      },
    );
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    AppLogger.e(
      'Provider failed',
      context: <String, Object?>{
        'provider': provider.name ?? provider.runtimeType,
      },
      error: error,
      stackTrace: stackTrace,
    );
  }

  String _summarize(Object? value) {
    final text = value.toString();
    return text.length > 200 ? '${text.substring(0, 200)}…' : text;
  }
}
