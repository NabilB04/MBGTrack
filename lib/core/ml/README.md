# core/ml

ML runtime plumbing shared across features. Per task scope, the AI Food Scanner itself is **not** delivered in Phase 1.

Files added in Phase 5 (AI Food Scanner):

- `tflite_runner.dart` — loads the quantized model from bundled assets (`assets/ml/`) or from Firebase ML model hosting; runs inference with NNAPI/GPU/CPU delegate selection.
- `image_preprocess.dart` — crop, normalize, resize per model input.
- `model_registry.dart` — version pinning so every scan stamps `modelVersion` (architecture §12.6).

Phase 1 simply reserves the namespace.
