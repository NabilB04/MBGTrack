// MBGTrack — App Config provider.
//
// Holds the AppConfig resolved by lib/bootstrap.dart and overridden on the
// root ProviderScope. Throwing the default ensures any code that reads it
// before bootstrap fails fast in tests rather than silently using prod.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbgtrack/core/config/app_config.dart';

final Provider<AppConfig> appConfigProvider = Provider<AppConfig>(
  (Ref<AppConfig> ref) => throw StateError(
    'appConfigProvider must be overridden in the root ProviderScope. '
    'Call bootstrapAndRun() from one of the lib/main_<flavor>.dart files.',
  ),
  name: 'appConfigProvider',
);
