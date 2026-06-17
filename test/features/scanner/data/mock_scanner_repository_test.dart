// MBGTrack — MockScannerRepository tests.

import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/scanner/data/ml/mock_classifier.dart';
import 'package:mbgtrack/features/scanner/data/repositories/mock_scanner_repository.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_request.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';
import 'package:mbgtrack/features/scanner/domain/scanner_failures.dart';

CapturedImage _goodImage({int seed = 17}) {
  // Mid-luminance bytes so the preprocessor accepts.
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

CapturedImage _tooSmall() {
  final bytes = List<int>.generate(2 * 1024, (int i) => 100);
  return CapturedImage(
    bytes: bytes,
    width: 100,
    height: 100,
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

void main() {
  late MockScannerRepository repo;

  setUp(() {
    repo = MockScannerRepository(
      clock: () => DateTime(2026, 6, 8, 12, 30),
    )..attachRunner(buildMockClassifier(
        warmupDelay: Duration.zero,
        inferenceDelay: Duration.zero,
        forcedLabels: const <String>[
          'nasi_putih',
          'telur_balado',
          'tumis_kangkung',
        ],
      ));
  });

  tearDown(() async {
    await repo.dispose();
  });

  group('validateImage', () {
    test('passes a well-lit, sufficiently-large image', () async {
      final result = await repo.validateImage(_goodImage());
      expect(result.isRight(), isTrue);
      result.fold((_) {}, (bool ok) => expect(ok, isTrue));
    });

    test('returns Right(false) when the image is too small', () async {
      final result = await repo.validateImage(_tooSmall());
      result.fold(
        (_) => fail('expected Right(false), not Left'),
        (bool ok) => expect(ok, isFalse),
      );
    });

    test('returns Right(false) when the frame is too dark', () async {
      final result = await repo.validateImage(_tooDark());
      result.fold((_) => fail('expected Right'), (bool ok) => expect(ok, isFalse));
    });
  });

  group('analyze', () {
    ScanRequest requestFor(CapturedImage image) => ScanRequest(
          image: image,
          ageBand: AgeBand.primary,
          source: ScanSource.liveCapture,
        );

    test('returns a populated ScanResult on the happy path', () async {
      final result = await repo.analyze(requestFor(_goodImage()));
      expect(result.isRight(), isTrue);
      result.fold((_) => fail('expected Right'), (ScanResult r) {
        expect(r.classifications, hasLength(3));
        expect(
          r.classifications.first.confidence,
          greaterThanOrEqualTo(r.classifications.last.confidence),
        );
        expect(r.totalNutrition.kcal, greaterThan(0));
        expect(r.path, ScanInferencePath.onDevice);
        expect(r.modelVersion, isNotEmpty);
      });
    });

    test('image quality failures bubble as ImageQualityFailure', () async {
      final result = await repo.analyze(requestFor(_tooDark()));
      result.fold(
        (failure) => expect(failure, isA<ImageQualityFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('records the result in history', () async {
      await repo.analyze(requestFor(_goodImage(seed: 1)));
      await repo.analyze(requestFor(_goodImage(seed: 2)));
      final history = await repo.loadHistory();
      history.fold((_) => fail('expected Right'), (results) {
        expect(results.length, 2);
        // History is newest-first.
        expect(
          results.first.completedAt.isAtSameMomentAs(DateTime(2026, 6, 8, 12, 30)),
          isTrue,
        );
      });
    });

    test('without a runner the repository surfaces ModelUnavailableFailure',
        () async {
      final bareRepo = MockScannerRepository(
        clock: () => DateTime(2026, 6, 8, 12, 30),
      );
      addTearDown(() async {
        await bareRepo.dispose();
      });
      final result = await bareRepo.analyze(requestFor(_goodImage()));
      result.fold(
        (failure) => expect(failure, isA<ModelUnavailableFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('flags missing-protein anomaly when only staple + veg are present',
        () async {
      final bareRepo = MockScannerRepository(
        clock: () => DateTime(2026, 6, 8, 12, 30),
      )..attachRunner(buildMockClassifier(
          warmupDelay: Duration.zero,
          inferenceDelay: Duration.zero,
          forcedLabels: const <String>['nasi_putih', 'tumis_kangkung'],
        ));
      addTearDown(() async {
        await bareRepo.dispose();
      });
      final result = await bareRepo.analyze(requestFor(_goodImage()));
      result.fold(
        (_) => fail('expected Right'),
        (ScanResult r) {
          expect(r.anomalies, contains(ScanAnomaly.missingProtein));
        },
      );
    });
  });

  group('watchHistory', () {
    test('emits the current history snapshot synchronously on listen',
        () async {
      await repo.analyze(ScanRequest(
        image: _goodImage(),
        ageBand: AgeBand.primary,
        source: ScanSource.liveCapture,
      ));
      final first = await repo.watchHistory().first;
      expect(first, hasLength(1));
    });
  });
}
