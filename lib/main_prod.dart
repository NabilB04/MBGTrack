// MBGTrack — PROD flavor entrypoint.
//
// Targets the production Firebase project. Crashlytics, Performance, and App
// Check are enforced. This is the entrypoint used by Play Store / App Store
// release builds and the public web deployment.

import 'package:mbgtrack/bootstrap.dart';
import 'package:mbgtrack/core/config/flavor.dart';

Future<void> main() => bootstrapAndRun(Flavor.prod);
