// MBGTrack — ScanController.
//
// Owns the camera-flow state machine for one analysis session:
//
//   idle          → page just opened, runner warming up
//   capturing     → camera preview live, awaiting shutter
//   reviewing     → captured image shown for accept / retake
//   analyzing     → preprocessor + classifier running
//   ready         → ScanResult available
//   failed        → unrecoverable error; user picks retake / back
//
// The controller is intentionally scoped (not autoDispose) so the camera
// page can pop the result page and still see the last result. The
// scan-result page can also re-open it via `loadResultById` once Phase 7
// adds Firestore-backed history reads.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/core/logging/app_logger.dart';
import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_request.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';
import 'package:mbgtrack/features/scanner/domain/scanner_failures.dart';
import 'package:mbgtrack/features/scanner/presentation/providers/scanner_providers.dart';

enum ScanStage {
  idle,
  capturing,
  reviewing,
  analyzing,
  ready,
  failed,
}

class ScanState {
  const ScanState({
    this.stage = ScanStage.idle,
    this.captured,
    this.result,
    this.failure,
    this.qualityHint,
    this.activeAgeBand = AgeBand.primary,
  });

  final ScanStage stage;

  /// Image awaiting analysis. Set by `setCapture`, cleared by `reset`.
  final CapturedImage? captured;

  /// Result of the most recent analyze() call.
  final ScanResult? result;

  /// Last failure shown on screen.
  final Failure? failure;

  /// Soft hint from the preprocessor — surfaces "gambar buram, coba
  /// lagi" without bouncing the user out of the review stage.
  final String? qualityHint;

  /// Cohort the controller scores against. Defaults to primary; live
  /// integration with the parent feed (Phase 8) will override.
  final AgeBand activeAgeBand;

  bool get isBusy =>
      stage == ScanStage.analyzing || stage == ScanStage.capturing;

  ScanState copyWith({
    ScanStage? stage,
    CapturedImage? captured,
    bool clearCaptured = false,
    ScanResult? result,
    bool clearResult = false,
    Failure? failure,
    bool clearFailure = false,
    String? qualityHint,
    bool clearQualityHint = false,
    AgeBand? activeAgeBand,
  }) {
    return ScanState(
      stage: stage ?? this.stage,
      captured: clearCaptured ? null : (captured ?? this.captured),
      result: clearResult ? null : (result ?? this.result),
      failure: clearFailure ? null : (failure ?? this.failure),
      qualityHint:
          clearQualityHint ? null : (qualityHint ?? this.qualityHint),
      activeAgeBand: activeAgeBand ?? this.activeAgeBand,
    );
  }
}

class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() {
    // Eagerly warm up the TFLite runner so the first analyze() doesn't
    // pay the model-load latency. We don't await — the camera UI shows
    // a "memuat model" toast while it lands.
    unawaited(ref.read(tfliteRunnerProvider).ensureLoaded());
    return const ScanState();
  }

  // ---------------------------------------------------------------------------
  // Stage transitions (driven by the pages)
  // ---------------------------------------------------------------------------

  /// Camera page entered.
  void enterCamera() {
    state = state.copyWith(
      stage: ScanStage.capturing,
      clearCaptured: true,
      clearFailure: true,
      clearQualityHint: true,
    );
  }

  /// Camera reported a capture. Validates the image quality and either
  /// transitions to `reviewing` or stays on the camera with a hint.
  Future<bool> setCapture(CapturedImage image) async {
    state = state.copyWith(captured: image, clearFailure: true);
    final useCase = ref.read(validateScanImageProvider);
    final result = await useCase(image);
    return result.fold(
      (Failure f) {
        AppLogger.w('ScanController.setCapture validation failed', error: f);
        state = state.copyWith(
          stage: ScanStage.failed,
          failure: f,
          clearCaptured: true,
        );
        return false;
      },
      (bool ok) {
        if (!ok) {
          state = state.copyWith(
            stage: ScanStage.capturing,
            qualityHint: 'Gambar belum cukup jelas. Coba ambil ulang.',
            clearCaptured: true,
          );
          return false;
        }
        state = state.copyWith(
          stage: ScanStage.reviewing,
          clearQualityHint: true,
        );
        return true;
      },
    );
  }

  /// User rejected the preview and wants another shot.
  void retake() {
    state = state.copyWith(
      stage: ScanStage.capturing,
      clearCaptured: true,
      clearQualityHint: true,
    );
  }

  /// User accepted the preview — kick off the classifier.
  Future<void> analyze({
    String? batchId,
    String? menuId,
    List<String> expectedFoodCatalogIds = const <String>[],
  }) async {
    final image = state.captured;
    if (image == null) {
      // Defensive: the page shouldn't allow analyze() without a capture,
      // but if it does we surface a soft failure rather than crashing.
      state = state.copyWith(
        stage: ScanStage.failed,
        failure: const CameraCaptureFailure(
          message: 'Tidak ada foto untuk dianalisis.',
          code: 'scanner/no-capture',
        ),
      );
      return;
    }

    state = state.copyWith(
      stage: ScanStage.analyzing,
      clearFailure: true,
      clearQualityHint: true,
    );

    final request = ScanRequest(
      image: image,
      ageBand: state.activeAgeBand,
      source: ScanSource.liveCapture,
      batchId: batchId,
      menuId: menuId,
      expectedFoodCatalogIds: expectedFoodCatalogIds,
    );

    final useCase = ref.read(analyzeMealProvider);
    final result = await useCase(request);
    result.fold(
      (Failure f) {
        AppLogger.w('ScanController.analyze failed', error: f);
        state = state.copyWith(stage: ScanStage.failed, failure: f);
      },
      (ScanResult r) {
        state = state.copyWith(stage: ScanStage.ready, result: r);
      },
    );
  }

  /// Lets the page change cohort (Parent feed in Phase 8 wires the
  /// child's age band; everywhere else uses the SPPG default).
  void setAgeBand(AgeBand band) {
    state = state.copyWith(activeAgeBand: band);
  }

  /// Clears the result + failure but keeps the cohort selection so the
  /// next scan is a single tap.
  void reset() {
    state = ScanState(activeAgeBand: state.activeAgeBand);
  }
}

/// Singleton controller for the camera flow. NotifierProvider (not
/// AsyncNotifier) because the state machine has discrete stages — using
/// AsyncValue would obscure the difference between "analyzing" and
/// "loading model on cold start".
final NotifierProvider<ScanController, ScanState> scanControllerProvider =
    NotifierProvider<ScanController, ScanState>(
  ScanController.new,
  name: 'scanControllerProvider',
);
