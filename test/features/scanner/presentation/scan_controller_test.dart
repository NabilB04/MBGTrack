// MBGTrack — ScanController tests.
//
// Drives the four-stage state machine through ProviderContainer with the
// real MockScannerRepository (using a deterministic mock classifier) so
// the test exercises the full pipeline that the camera flow lives on.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/scanner/data/ml/mock_classifier.dart';
import 'package:mbgtrack/features/scanner/data/ml/tflite_runner.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_score.dart';
import 'package:mbgtrack/features/scanner/presentation/controllers/scan_controller.dart';
import 'package:mbgtrack/features/scanner/presentation/providers/scanner_providers.dart';

CapturedImage _goodImage({int seed = 17}) {
  final bytes = List<int>.generate(
    32 * 1024,
    (int i) => 60 + ((i * seed) % 130),
  );
  return CapturedImage(
    bytes: bytes,
    width: 1280,
    height: 720,
    format: 'image/jpeg',
    capturedAt: DateTime(2026, 6, 8, 12),
  );
}

CapturedImage _tooDark() {
  final bytes = List<int>.generate(32 * 1024, (int i) => 8);
  return CapturedImage(
    bytes: bytes,
    width: 1280,
    height: 720,
    format: 'image/jpeg',
    capturedAt: DateTime(2026, 6, 8, 12),
  );
}

ProviderContainer _container() {
  final container = ProviderContainer(
    overrides: <Override>[
      tfliteRunnerProvider.overrideWith(
        (Ref<TfliteRunner> ref) => buildMockClassifier(
          warmupDelay: Duration.zero,
          inferenceDelay: Duration.zero,
          forcedLabels: const <String>[
            'nasi_putih',
            'ayam_goreng',
            'tumis_kangkung',
            'pisang_ambon',
          ],
        ),
      ),
    ],
  );
  return container;
}

void main() {
  late ProviderContainer container;

  setUp(() {
    container = _container();
  });

  tearDown(() => container.dispose());

  test('initial state is idle', () {
    final state = container.read(scanControllerProvider);
    expect(state.stage, ScanStage.idle);
    expect(state.captured, isNull);
    expect(state.result, isNull);
  });

  test('enterCamera transitions to capturing', () {
    container.read(scanControllerProvider.notifier).enterCamera();
    expect(container.read(scanControllerProvider).stage, ScanStage.capturing);
  });

  test('setCapture (good image) transitions to reviewing', () async {
    final ctrl = container.read(scanControllerProvider.notifier);
    ctrl.enterCamera();
    final ok = await ctrl.setCapture(_goodImage());
    expect(ok, isTrue);
    final state = container.read(scanControllerProvider);
    expect(state.stage, ScanStage.reviewing);
    expect(state.captured, isNotNull);
  });

  test('setCapture (bad image) stays on capturing with a hint', () async {
    final ctrl = container.read(scanControllerProvider.notifier);
    ctrl.enterCamera();
    final ok = await ctrl.setCapture(_tooDark());
    expect(ok, isFalse);
    final state = container.read(scanControllerProvider);
    expect(state.stage, ScanStage.capturing);
    expect(state.qualityHint, isNotNull);
    expect(state.captured, isNull);
  });

  test('analyze() runs the pipeline and lands on ready', () async {
    final ctrl = container.read(scanControllerProvider.notifier)
      ..enterCamera()
      ..setAgeBand(AgeBand.primary);
    final ok = await ctrl.setCapture(_goodImage());
    expect(ok, isTrue);
    await ctrl.analyze();
    final state = container.read(scanControllerProvider);
    expect(state.stage, ScanStage.ready);
    expect(state.result, isNotNull);
    expect(state.result!.classifications, isNotEmpty);
    // Every band is one of the four allowed values.
    expect(
      ScanScoreBand.values.contains(state.result!.score.band),
      isTrue,
    );
  });

  test('analyze() without a capture surfaces failed', () async {
    final ctrl = container.read(scanControllerProvider.notifier)
      ..enterCamera();
    await ctrl.analyze();
    final state = container.read(scanControllerProvider);
    expect(state.stage, ScanStage.failed);
    expect(state.failure, isNotNull);
  });

  test('retake clears the capture and goes back to capturing', () async {
    final ctrl = container.read(scanControllerProvider.notifier)
      ..enterCamera();
    await ctrl.setCapture(_goodImage());
    ctrl.retake();
    final state = container.read(scanControllerProvider);
    expect(state.stage, ScanStage.capturing);
    expect(state.captured, isNull);
  });

  test('reset clears state but keeps the cohort selection', () async {
    final ctrl = container.read(scanControllerProvider.notifier)
      ..enterCamera()
      ..setAgeBand(AgeBand.juniorSecondary);
    await ctrl.setCapture(_goodImage());
    await ctrl.analyze();
    ctrl.reset();
    final state = container.read(scanControllerProvider);
    expect(state.stage, ScanStage.idle);
    expect(state.activeAgeBand, AgeBand.juniorSecondary);
    expect(state.result, isNull);
  });
}
