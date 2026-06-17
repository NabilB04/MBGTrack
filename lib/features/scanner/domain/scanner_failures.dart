// MBGTrack — AI Food Scanner failures.
//
// Specialization of core/error/failure.dart for the scanner bounded
// context. Surface kept narrow on purpose: the camera flow distinguishes
// between "user can fix this" (permission, capture, image quality) and
// "system needs help" (model unavailable, classifier crash).

import 'package:mbgtrack/core/error/failure.dart';

/// User denied the camera (or microphone for video). Reversible — the
/// preview page routes back to settings.
class CameraPermissionFailure extends Failure {
  const CameraPermissionFailure({super.message, super.code, super.cause});
}

/// Hardware level: no camera available, plugin failed to init, or the
/// take-picture call threw. Surface a "coba lagi" CTA.
class CameraCaptureFailure extends Failure {
  const CameraCaptureFailure({super.message, super.code, super.cause});
}

/// Captured image is too blurry / dark / small to feed the classifier.
/// The preprocessor surfaces this; the result page suggests a retake
/// rather than running inference on garbage input.
class ImageQualityFailure extends Failure {
  const ImageQualityFailure({super.message, super.code, super.cause});
}

/// TFLite model file missing, wrong version, or failed to load. Phase 5
/// uses a placeholder mock so this only fires when explicitly toggled in
/// tests.
class ModelUnavailableFailure extends Failure {
  const ModelUnavailableFailure({super.message, super.code, super.cause});
}

/// Inference itself crashed (delegate fault, OOM on a low-end device,
/// shape mismatch). Hard fail because we can't trust partial outputs.
class ClassifierFailure extends Failure {
  const ClassifierFailure({super.message, super.code, super.cause});
}

/// AKG / nutrition lookup couldn't resolve a label to a `foodCatalog`
/// row. Soft failure — the result still renders with the on-device
/// nutrition estimate; the catalog enrichment retries in the background.
class NutritionLookupFailure extends Failure {
  const NutritionLookupFailure({super.message, super.code, super.cause});
}
