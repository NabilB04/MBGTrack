// MBGTrack — STAGING flavor entrypoint.
//
// Used for QA / UAT against the staging Firebase project. Behaves like prod
// for hardening (App Check, Crashlytics) but allows debug builds and
// non-public release channels (Firebase App Distribution / TestFlight).

import 'package:mbgtrack/bootstrap.dart';
import 'package:mbgtrack/core/config/flavor.dart';

Future<void> main() => bootstrapAndRun(Flavor.staging);
