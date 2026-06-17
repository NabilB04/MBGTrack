// MBGTrack — Default entrypoint.
//
// Convenience shim so plain `flutter run` and IDEs that hard-code
// `lib/main.dart` work out-of-the-box. Forwards to the DEV flavor;
// production builds always go through main_prod.dart with explicit
// `--target` and Firebase config (architecture §4 flavors).

import 'package:mbgtrack/main_dev.dart' as dev;

Future<void> main() => dev.main();
