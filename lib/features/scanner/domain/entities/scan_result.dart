// MBGTrack — AI Food Scanner: ScanResult.
//
// What the repository returns once classification + nutrition lookup +
// scoring have all completed. The shape mirrors
// `cookingBatches/{id}/scans/{scanId}` from architecture §7.3:
//
//   - imageRef          — Cloud Storage path or `gs://` URI (set later
//                         by the upload step in Phase 7);
//   - onDeviceLabels[]  — what the local TFLite model returned;
//   - cloudLabels[]     — populated when verification fired (Phase 7);
//   - nutrition{}       — TKPI-resolved per-portion values;
//   - akgComplianceScore — the [`ScanScore`](scan_score.dart:1) value;
//   - anomalies[], modelVersion, deviceId, capturedAt, syncedAt.
//
// Phase 5 surfaces only the on-device branch; cloud verification queues
// in Phase 7 (architecture §12.4) without changing this shape.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/scanner/domain/entities/food_classification.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_request.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_score.dart';

enum ScanInferencePath {
  /// On-device TFLite returned a high-confidence result (default in
  /// Phase 5 — every scan is on-device).
  onDevice,

  /// Confidence below threshold or quality flag tripped → queued for
  /// cloud verification. Phase 7 populates the cloud half asynchronously.
  pendingCloudVerification,

  /// Cloud verification finished and overrode / confirmed the on-device
  /// labels.
  cloudVerified;

  String get wire {
    switch (this) {
      case ScanInferencePath.onDevice:
        return 'on_device';
      case ScanInferencePath.pendingCloudVerification:
        return 'pending_cloud';
      case ScanInferencePath.cloudVerified:
        return 'cloud_verified';
    }
  }
}

enum ScanAnomaly {
  /// Confidence below threshold across all classifications.
  lowConfidence,

  /// One of the expected categories (staple / protein / vegetable) is
  /// absent from the predicted plate.
  missingProtein,
  missingStaple,
  missingVegetable,

  /// Aggregate portion grams below the cohort's per-meal floor.
  undersizedPortion,

  /// Photo blurry / dim — preprocessor flagged for retake.
  badImageQuality;

  String get wire {
    switch (this) {
      case ScanAnomaly.lowConfidence:
        return 'low_confidence';
      case ScanAnomaly.missingProtein:
        return 'missing_protein';
      case ScanAnomaly.missingStaple:
        return 'missing_staple';
      case ScanAnomaly.missingVegetable:
        return 'missing_vegetable';
      case ScanAnomaly.undersizedPortion:
        return 'undersized_portion';
      case ScanAnomaly.badImageQuality:
        return 'bad_image_quality';
    }
  }

  String get displayName {
    switch (this) {
      case ScanAnomaly.lowConfidence:
        return 'Confidence rendah';
      case ScanAnomaly.missingProtein:
        return 'Lauk hewani tidak terdeteksi';
      case ScanAnomaly.missingStaple:
        return 'Makanan pokok tidak terdeteksi';
      case ScanAnomaly.missingVegetable:
        return 'Sayur tidak terdeteksi';
      case ScanAnomaly.undersizedPortion:
        return 'Porsi di bawah target';
      case ScanAnomaly.badImageQuality:
        return 'Kualitas gambar rendah';
    }
  }
}

class ScanResult extends Equatable {
  const ScanResult({
    required this.id,
    required this.request,
    required this.classifications,
    required this.totalNutrition,
    required this.score,
    required this.anomalies,
    required this.path,
    required this.modelVersion,
    required this.capturedAt,
    required this.completedAt,
    this.imageRef,
    this.deviceId,
  });

  /// Stable id (`scan_${capturedAtMillis}_${shortHash}`). Reused as the
  /// `cookingBatches/{batchId}/scans/{scanId}` doc id later.
  final String id;

  /// Original request so the result page can surface the source / cohort.
  final ScanRequest request;

  /// Predicted foods on the plate, sorted by descending confidence.
  final List<FoodClassification> classifications;

  /// Sum across [classifications]. Pre-computed so widgets don't have
  /// to walk the list.
  final NutritionProfile totalNutrition;

  /// Excellent / good / needs improvement / poor + adequacy bars.
  final ScanScore score;

  /// Empty when the plate looks healthy.
  final List<ScanAnomaly> anomalies;

  /// On-device vs pending cloud vs cloud-verified.
  final ScanInferencePath path;

  /// `mbg-tflite-food-classifier-v0.x` etc. Stamped on every scan per
  /// architecture §12.6.
  final String modelVersion;

  final DateTime capturedAt;
  final DateTime completedAt;

  /// Cloud Storage reference once uploaded. Phase 5 leaves this null —
  /// images stay local on the high-confidence path (architecture §12.3).
  final String? imageRef;

  final String? deviceId;

  /// True when nothing tripped any anomaly bucket.
  bool get isClean => anomalies.isEmpty;

  /// True when a retake is recommended (low confidence or bad quality).
  bool get suggestsRetake =>
      anomalies.contains(ScanAnomaly.lowConfidence) ||
      anomalies.contains(ScanAnomaly.badImageQuality);

  Duration get inferenceLatency => completedAt.difference(capturedAt);

  @override
  List<Object?> get props => <Object?>[
        id,
        request,
        classifications,
        totalNutrition,
        score,
        anomalies,
        path,
        modelVersion,
        capturedAt,
        completedAt,
        imageRef,
        deviceId,
      ];
}
