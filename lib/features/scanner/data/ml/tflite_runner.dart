// MBGTrack — TFLite runner interface + placeholder.
//
// Phase 5 ships the *interface* and a fake implementation so the
// repository / controller / pages can be exercised end-to-end without
// shipping a real `.tflite` model. Phase 7 (or whenever the model
// hosting + Firebase ML downloader land — architecture §12.3) drops in a
// concrete `TfliteFoodClassifier` behind this same contract.
//
// The interface is intentionally narrow: classify a preprocessed frame
// into top-k labels with confidence + portion + segmentation area. The
// repository is responsible for resolving labels into TKPI nutrition.

import 'package:meta/meta.dart';

import 'package:mbgtrack/features/scanner/data/preprocessing/image_preprocessor.dart';

/// Output of one head of the multi-head classifier
/// (architecture §12.3): a label, its softmax confidence, the regressed
/// portion in grams, and the segmentation mask area as a fraction.
@immutable
class TfliteClassification {
  const TfliteClassification({
    required this.label,
    required this.confidence,
    required this.portionGrams,
    this.maskAreaPct,
    this.boundingBoxNormalized,
    this.alternativeLabels = const <String>[],
  });

  final String label;
  final double confidence;
  final double portionGrams;
  final double? maskAreaPct;
  final List<double>? boundingBoxNormalized;
  final List<String> alternativeLabels;
}

/// Pure-Dart contract over the TFLite (or whatever future runtime)
/// inference call. The repository depends on this — never on the
/// `tflite_flutter` plugin directly.
abstract interface class TfliteRunner {
  /// `mbg-tflite-food-classifier-vX.Y` (or the hosted model id from
  /// Firebase ML). Stamped on every scan per architecture §12.6.
  String get modelVersion;

  /// True once the model is loaded and ready. The repository awaits this
  /// before the first inference so the camera page can show a "memuat
  /// model" toast on cold start.
  Future<bool> ensureLoaded();

  /// Run inference on [frame]. Phase 5 is single-shot; Phase 7 streams
  /// from CameraController frames at 1–2 FPS for the live preview.
  Future<List<TfliteClassification>> classify(PreprocessedFrame frame);

  /// Releases native resources. Called when the camera page is popped
  /// off the navigator.
  Future<void> dispose();
}

/// Phase 5 placeholder: pretends to load instantly and returns whatever
/// the test / fixture-driven mock plugged in. Production replaces this
/// with a `TfliteFoodClassifier` backed by `tflite_flutter`.
class PlaceholderTfliteRunner implements TfliteRunner {
  PlaceholderTfliteRunner({
    this.modelVersion = 'mbg-tflite-food-classifier-v0.1-placeholder',
    this.warmupDelay = const Duration(milliseconds: 120),
    Future<List<TfliteClassification>> Function(PreprocessedFrame frame)?
        onClassify,
  }) : _onClassify = onClassify ?? _emptyClassify;

  @override
  final String modelVersion;

  /// Simulated cold-start delay. The camera page shows the loading
  /// indicator while this resolves so the UX matches a real model load.
  final Duration warmupDelay;

  final Future<List<TfliteClassification>> Function(PreprocessedFrame frame)
      _onClassify;

  bool _loaded = false;

  @override
  Future<bool> ensureLoaded() async {
    if (_loaded) return true;
    if (warmupDelay > Duration.zero) {
      await Future<void>.delayed(warmupDelay);
    }
    _loaded = true;
    return true;
  }

  @override
  Future<List<TfliteClassification>> classify(PreprocessedFrame frame) async {
    if (!_loaded) {
      await ensureLoaded();
    }
    return _onClassify(frame);
  }

  @override
  Future<void> dispose() async {
    _loaded = false;
  }
}

Future<List<TfliteClassification>> _emptyClassify(PreprocessedFrame _) async {
  return const <TfliteClassification>[];
}
