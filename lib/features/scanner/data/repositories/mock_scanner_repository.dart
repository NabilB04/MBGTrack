// MBGTrack — MockScannerRepository.
//
// Phase 5 stand-in for the production scanner. Implements the full
// [ScannerRepository] contract on top of:
//
//   ImagePreprocessor  → quality + frame prep
//   TfliteRunner       → on-device classification (placeholder runner)
//   FoodCatalog        → label → MenuItemCategory + per-100g nutrition
//   computeScanScore   → AKG-band → four-band ScanScore
//
// The repository is also responsible for anomaly detection
// (architecture §12.7-style heuristics): missing protein / staple /
// vegetable, undersized portion, low confidence, bad image quality.

import 'dart:async';

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/menu/data/fixtures/akg_targets.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_target.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/scanner/data/fixtures/food_catalog.dart';
import 'package:mbgtrack/features/scanner/data/ml/tflite_runner.dart';
import 'package:mbgtrack/features/scanner/data/preprocessing/image_preprocessor.dart';
import 'package:mbgtrack/features/scanner/data/scoring/compute_scan_score.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/domain/entities/food_classification.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_request.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';
import 'package:mbgtrack/features/scanner/domain/repositories/scanner_repository.dart';
import 'package:mbgtrack/features/scanner/domain/scanner_failures.dart';

class MockScannerRepository implements ScannerRepository {
  MockScannerRepository({
    ImagePreprocessor? preprocessor,
    TfliteRunner? runner,
    double confidenceThreshold = 0.55,
    double undersizedTotalGrams = 200,
    DateTime Function()? clock,
  })  : _preprocessor = preprocessor ?? const ImagePreprocessor(),
        _runner = runner,
        _confidenceThreshold = confidenceThreshold,
        _undersizedTotalGrams = undersizedTotalGrams,
        _clock = clock ?? DateTime.now;

  final ImagePreprocessor _preprocessor;

  /// Lazily resolves to a runner. Tests inject their own; production
  /// providers wire the placeholder + mock classifier.
  TfliteRunner? _runner;

  /// Below this confidence on the top-1 we flag the scan as
  /// `lowConfidence`.
  final double _confidenceThreshold;

  /// Aggregate plate weight below this is `undersizedPortion`.
  final double _undersizedTotalGrams;

  final DateTime Function() _clock;

  final List<ScanResult> _history = <ScanResult>[];
  final StreamController<List<ScanResult>> _historyCtl =
      StreamController<List<ScanResult>>.broadcast();

  TfliteRunner _ensureRunner() {
    final r = _runner;
    if (r == null) {
      throw StateError(
        'MockScannerRepository was not given a TfliteRunner. Did you '
        'forget to bind it via the providers?',
      );
    }
    return r;
  }

  /// Test seam: lets unit tests / providers attach a runner after
  /// construction (e.g., from a Riverpod Provider).
  // ignore: use_setters_to_change_properties
  void attachRunner(TfliteRunner runner) {
    _runner = runner;
  }

  @override
  Future<Either<Failure, bool>> validateImage(CapturedImage image) async {
    return _preprocessor.prepare(image).fold(
          (Failure f) {
            // Quality gates aren't fatal — we report them as Right(false)
            // so the controller can suggest a retake without crashing the
            // pipeline. Decode-time hard fails do bubble up as Left.
            if (f is ImageQualityFailure) {
              return Right<Failure, bool>(false);
            }
            return Left<Failure, bool>(f);
          },
          (PreprocessedFrame _) => const Right<Failure, bool>(true),
        );
  }

  @override
  Future<Either<Failure, ScanResult>> analyze(ScanRequest request) async {
    final TfliteRunner runner;
    try {
      runner = _ensureRunner();
    } on StateError catch (e) {
      return Left<Failure, ScanResult>(
        ModelUnavailableFailure(
          message: 'Model belum dimuat: ${e.message}',
          code: 'scanner/runner-missing',
          cause: e,
        ),
      );
    }

    final framePrep = _preprocessor.prepare(request.image);
    if (framePrep.isLeft()) {
      return framePrep.fold(
        (Failure f) => Left<Failure, ScanResult>(f),
        (_) => throw StateError('unreachable'),
      );
    }
    final frame = framePrep.getOrElse(
      () => throw StateError('unreachable'),
    );

    try {
      await runner.ensureLoaded();
    } on Object catch (e) {
      return Left<Failure, ScanResult>(
        ModelUnavailableFailure(
          message: 'Gagal memuat model: $e',
          code: 'scanner/load-failed',
          cause: e,
        ),
      );
    }

    List<TfliteClassification> raw;
    try {
      raw = await runner.classify(frame);
    } on Object catch (e) {
      // We could log via AppLogger here once the controller test
      // expects it — Phase 7 wires the telemetry breadcrumb.
      return Left<Failure, ScanResult>(
        ClassifierFailure(
          message: 'Inferensi gagal: $e',
          code: 'scanner/inference-failed',
          cause: e,
        ),
      );
    }

    if (raw.isEmpty) {
      return Left<Failure, ScanResult>(
        ClassifierFailure(
          message: 'Model tidak mengembalikan label apa pun.',
          code: 'scanner/empty-output',
        ),
      );
    }

    // Map raw classifications → domain via the food catalog.
    final classifications = <FoodClassification>[];
    for (final TfliteClassification c in raw) {
      final entry = foodCatalogByLabel(c.label);
      if (entry == null) {
        // Skip unmapped labels. The result page surfaces a "tidak
        // dikenali" hint when the count is non-zero.
        continue;
      }
      final nutrition = entry.nutritionForPortion(c.portionGrams);
      classifications.add(
        FoodClassification(
          label: entry.label,
          category: entry.category,
          confidence: c.confidence,
          estimatedPortionGrams: c.portionGrams,
          nutrition: nutrition,
          foodCatalogId: entry.id,
          boundingBoxNormalized: c.boundingBoxNormalized,
          maskAreaPct: c.maskAreaPct,
          alternativeLabels: c.alternativeLabels,
        ),
      );
    }
    classifications.sort(
      (FoodClassification a, FoodClassification b) =>
          b.confidence.compareTo(a.confidence),
    );

    // Aggregate nutrition.
    var total = NutritionProfile.zero;
    for (final FoodClassification c in classifications) {
      total = NutritionProfile.sum(total, c.nutrition);
    }

    // AKG target for the cohort (per-meal slice — scanner sees one
    // serving, not a full day).
    final AkgTarget target = perMealTarget(request.ageBand);

    final score = computeScanScore(
      profile: total,
      target: target,
      modelVersion: runner.modelVersion,
    );

    // Anomaly detection.
    final anomalies = _detectAnomalies(
      classifications: classifications,
      totalGrams: classifications.fold<double>(
        0,
        (double acc, FoodClassification c) => acc + c.estimatedPortionGrams,
      ),
      luminance: frame.luminance,
      blurScore: frame.blurScore,
    );

    final now = _clock();
    final id =
        'scan_${now.millisecondsSinceEpoch}_${classifications.length}';

    final result = ScanResult(
      id: id,
      request: request,
      classifications: classifications,
      totalNutrition: total,
      score: score,
      anomalies: anomalies,
      path: ScanInferencePath.onDevice,
      modelVersion: runner.modelVersion,
      capturedAt: request.image.capturedAt,
      completedAt: now,
      deviceId: request.deviceId,
    );

    _history.insert(0, result);
    _historyCtl.add(List<ScanResult>.unmodifiable(_history));

    return Right<Failure, ScanResult>(result);
  }

  @override
  Stream<List<ScanResult>> watchHistory() async* {
    yield List<ScanResult>.unmodifiable(_history);
    yield* _historyCtl.stream;
  }

  @override
  Future<Either<Failure, List<ScanResult>>> loadHistory() async {
    return Right<Failure, List<ScanResult>>(
      List<ScanResult>.unmodifiable(_history),
    );
  }

  /// Closes the broadcast controller. Wired to `ref.onDispose` in the
  /// providers file.
  Future<void> dispose() async {
    await _historyCtl.close();
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  List<ScanAnomaly> _detectAnomalies({
    required List<FoodClassification> classifications,
    required double totalGrams,
    required double luminance,
    required double blurScore,
  }) {
    final out = <ScanAnomaly>[];

    // Top-1 confidence floor.
    if (classifications.isEmpty ||
        classifications.first.confidence < _confidenceThreshold) {
      out.add(ScanAnomaly.lowConfidence);
    }

    // Plate composition heuristics.
    final hasStaple = classifications.any(
      (FoodClassification c) => c.category == MenuItemCategory.staple,
    );
    final hasAnimalProtein = classifications.any(
      (FoodClassification c) =>
          c.category == MenuItemCategory.animalProtein,
    );
    final hasPlantProtein = classifications.any(
      (FoodClassification c) =>
          c.category == MenuItemCategory.plantProtein,
    );
    final hasVegetable = classifications.any(
      (FoodClassification c) =>
          c.category == MenuItemCategory.vegetable ||
          c.category == MenuItemCategory.soup,
    );
    if (!hasStaple) out.add(ScanAnomaly.missingStaple);
    if (!hasAnimalProtein && !hasPlantProtein) {
      out.add(ScanAnomaly.missingProtein);
    }
    if (!hasVegetable) out.add(ScanAnomaly.missingVegetable);

    // Total portion floor.
    if (totalGrams < _undersizedTotalGrams) {
      out.add(ScanAnomaly.undersizedPortion);
    }

    // Image quality heuristics from the preprocessor stats.
    if (luminance < 50 || blurScore < 0.25) {
      out.add(ScanAnomaly.badImageQuality);
    }

    return out;
  }
}
