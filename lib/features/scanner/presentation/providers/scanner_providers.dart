// MBGTrack — Scanner providers.
//
// DI graph for the AI Food Scanner: TFLite runner → repository → use
// cases → history stream → controller. Mirrors the layering used in
// `menu_providers.dart` so swapping the placeholder runner for a real
// `tflite_flutter`-backed implementation in Phase 7 is a one-line
// change (override `tfliteRunnerProvider`).
//
// Phase 5 wires:
//   tfliteRunnerProvider -> PlaceholderTfliteRunner + mock plate seeder
//   scannerRepositoryProvider -> MockScannerRepository (with the runner
//                                attached lazily so tests can override
//                                either piece independently)

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/features/scanner/data/ml/mock_classifier.dart';
import 'package:mbgtrack/features/scanner/data/ml/tflite_runner.dart';
import 'package:mbgtrack/features/scanner/data/repositories/mock_scanner_repository.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';
import 'package:mbgtrack/features/scanner/domain/repositories/scanner_repository.dart';
import 'package:mbgtrack/features/scanner/domain/usecases/analyze_meal.dart';
import 'package:mbgtrack/features/scanner/domain/usecases/validate_scan_image.dart';
import 'package:mbgtrack/features/scanner/domain/usecases/watch_scan_history.dart';

// ---- Runtime ----------------------------------------------------------------

/// The active TFLite runner. Phase 5 binds the placeholder + mock
/// classifier; Phase 7 swaps in `TfliteFoodClassifier` backed by the
/// `tflite_flutter` plugin and Firebase ML model hosting
/// (architecture §12.3).
final Provider<TfliteRunner> tfliteRunnerProvider = Provider<TfliteRunner>(
  (Ref<TfliteRunner> ref) {
    final runner = buildMockClassifier();
    ref.onDispose(runner.dispose);
    return runner;
  },
  name: 'tfliteRunnerProvider',
);

// ---- Repository -------------------------------------------------------------

/// The active scanner repository. Wires the runner in lazily so tests can
/// stub the runner without instantiating the whole repo from scratch.
final Provider<ScannerRepository> scannerRepositoryProvider =
    Provider<ScannerRepository>(
  (Ref<ScannerRepository> ref) {
    final repo = MockScannerRepository();
    repo.attachRunner(ref.watch(tfliteRunnerProvider));
    ref.onDispose(repo.dispose);
    return repo;
  },
  name: 'scannerRepositoryProvider',
);

// ---- Use cases --------------------------------------------------------------

final Provider<ValidateScanImage> validateScanImageProvider =
    Provider<ValidateScanImage>(
  (Ref<ValidateScanImage> ref) =>
      ValidateScanImage(ref.watch(scannerRepositoryProvider)),
  name: 'validateScanImageProvider',
);

final Provider<AnalyzeMeal> analyzeMealProvider = Provider<AnalyzeMeal>(
  (Ref<AnalyzeMeal> ref) => AnalyzeMeal(ref.watch(scannerRepositoryProvider)),
  name: 'analyzeMealProvider',
);

final Provider<WatchScanHistory> watchScanHistoryProvider =
    Provider<WatchScanHistory>(
  (Ref<WatchScanHistory> ref) =>
      WatchScanHistory(ref.watch(scannerRepositoryProvider)),
  name: 'watchScanHistoryProvider',
);

// ---- Streams ----------------------------------------------------------------

/// Hot stream of every [ScanResult] produced this app session. Used by
/// the result page for the "kembali ke daftar" link and by the home
/// dashboard's recent-scans block (Phase 7).
final StreamProvider<List<ScanResult>> scanHistoryProvider =
    StreamProvider<List<ScanResult>>(
  (Ref<AsyncValue<List<ScanResult>>> ref) =>
      ref.watch(watchScanHistoryProvider).call(),
  name: 'scanHistoryProvider',
);
