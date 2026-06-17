// MBGTrack — DEV flavor entrypoint.
//
// Wires the dev flavor + dev Firebase project, then hands off to the shared
// bootstrap runner. Flavor is the only source of variance between entrypoints
// (see lib/core/config/flavor.dart and lib/bootstrap.dart).

import 'package:mbgtrack/bootstrap.dart';
import 'package:mbgtrack/core/config/flavor.dart';

Future<void> main() => bootstrapAndRun(Flavor.dev);
