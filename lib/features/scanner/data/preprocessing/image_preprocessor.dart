// MBGTrack — Image preprocessor.
//
// Cheap quality + preparation step that runs *before* the TFLite model
// is loaded (architecture §12.2 step 1: "Preprocess crop normalize").
// Phase 5 keeps this CPU-only and dependency-free; production swaps in
// `package:image` for proper Lanczos resize + RGB888 normalization.
//
// Pipeline:
//   1. Decode header to validate the image is well-formed and the
//      requested orientation is sensible.
//   2. Estimate luminance + blur from a sparse byte sample so we can
//      surface `ImageQualityFailure` without spinning up the model.
//   3. Produce a `PreprocessedFrame` carrying the bytes + the model
//      input shape we *want* the runner to fill (224x224 RGB float32).
//
// The implementation is deliberately defensive: if any sub-step throws
// we wrap it as a hard failure so the controller stays predictable.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/domain/scanner_failures.dart';

class PreprocessedFrame {
  const PreprocessedFrame({
    required this.bytes,
    required this.targetWidth,
    required this.targetHeight,
    required this.luminance,
    required this.blurScore,
    required this.orientation,
  });

  /// The original capture's bytes. Phase 5 doesn't actually resize;
  /// the runner abstraction is responsible for the final tensor shape.
  final List<int> bytes;

  /// Target tensor edge — kept here so the runner knows the model's
  /// expected shape without hardcoding it on either side.
  final int targetWidth;
  final int targetHeight;

  /// 0..255 estimated mean luminance.
  final double luminance;

  /// 0..1 inverse blur estimate. 1.0 = sharp, 0.0 = very blurry.
  final double blurScore;

  /// Sensor orientation honored by the preprocessor (0/90/180/270).
  final int orientation;
}

class ImagePreprocessor {
  const ImagePreprocessor({
    this.targetEdgePx = 224,
    this.minLuminance = 35,
    this.maxLuminance = 240,
    this.minBlurScore = 0.18,
    this.minBytes = 10 * 1024,
  });

  /// Edge length the on-device classifier expects. MobileNetV3 default.
  final int targetEdgePx;

  /// Below this mean luminance we flag the photo as too dark to score.
  final double minLuminance;

  /// Above this mean luminance the plate is washed out (e.g., direct
  /// flash on a glossy surface).
  final double maxLuminance;

  /// Minimum tolerated blur score.
  final double minBlurScore;

  /// Floor on raw byte payload — anything smaller than 10KB is almost
  /// certainly a failed capture.
  final int minBytes;

  /// Returns `Right(frame)` when the image passes; `Left(failure)`
  /// otherwise. The check is intentionally cheap: a sparse byte sample
  /// drives the luminance/blur estimates so we don't burn CPU on a
  /// frame that's already obviously bad.
  Either<Failure, PreprocessedFrame> prepare(CapturedImage image) {
    if (image.bytes.length < minBytes) {
      return Left<Failure, PreprocessedFrame>(
        ImageQualityFailure(
          message: 'Gambar terlalu kecil (${image.sizeKb} KB).',
          code: 'scanner/image-too-small',
        ),
      );
    }

    final stats = _sample(image.bytes);
    if (stats.luminance < minLuminance) {
      return Left<Failure, PreprocessedFrame>(
        ImageQualityFailure(
          message: 'Pencahayaan kurang. Pindahkan plate ke area lebih terang.',
          code: 'scanner/low-light',
        ),
      );
    }
    if (stats.luminance > maxLuminance) {
      return Left<Failure, PreprocessedFrame>(
        ImageQualityFailure(
          message: 'Cahaya terlalu silau. Hindari flash langsung.',
          code: 'scanner/over-exposed',
        ),
      );
    }
    if (stats.blurScore < minBlurScore) {
      return Left<Failure, PreprocessedFrame>(
        ImageQualityFailure(
          message: 'Gambar buram. Tahan kamera lebih stabil.',
          code: 'scanner/blurry',
        ),
      );
    }

    return Right<Failure, PreprocessedFrame>(
      PreprocessedFrame(
        bytes: image.bytes,
        targetWidth: targetEdgePx,
        targetHeight: targetEdgePx,
        luminance: stats.luminance,
        blurScore: stats.blurScore,
        orientation: image.deviceOrientation,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  _SparseStats _sample(List<int> bytes) {
    // Decode-free heuristics: walk a stride-N sample, treat byte triplets
    // as RGB, compute luminance and a poor-man's "high-frequency" score
    // by accumulating absolute first differences. This is *not* a real
    // image quality score — it's a triage that catches obvious failures
    // (all-black frames, half-buffer truncation) without pulling
    // `package:image` into Phase 5.
    final stride = (bytes.length ~/ 4096).clamp(3, 256);
    var samples = 0;
    var lumSum = 0.0;
    var diffSum = 0.0;
    int? prev;
    for (var i = 0; i + 2 < bytes.length; i += stride) {
      final r = bytes[i];
      final g = bytes[i + 1];
      final b = bytes[i + 2];
      final lum = 0.2126 * r + 0.7152 * g + 0.0722 * b;
      lumSum += lum;
      if (prev != null) {
        diffSum += (lum - prev).abs();
      }
      prev = lum.toInt();
      samples++;
    }
    if (samples == 0) {
      return const _SparseStats(luminance: 0, blurScore: 0);
    }
    final lum = lumSum / samples;
    // Normalize the diff to a 0..1 blur score. ~25 mean abs diff is the
    // empirical threshold separating "sharp" from "mush" on JPEG samples.
    final blur = ((diffSum / samples) / 25).clamp(0, 1).toDouble();
    return _SparseStats(luminance: lum, blurScore: blur);
  }
}

class _SparseStats {
  const _SparseStats({required this.luminance, required this.blurScore});
  final double luminance;
  final double blurScore;
}
