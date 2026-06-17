// MBGTrack — ScannerRepository contract.
//
// Pure-Dart domain interface for the AI scanner bounded context.
// Phase 5 ships a mock implementation that runs a deterministic
// classifier on the captured image; Phase 7+ swaps in the real TFLite
// runner + cloud verification queue (architecture §12.2 two-tier
// inference) without touching this contract.
//
// Every fallible boundary returns `Either<Failure, T>`.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_request.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';

abstract interface class ScannerRepository {
  /// Quality / blur / luminance check on [image]. Cheap and synchronous
  /// from the caller's perspective — runs before the model is loaded so
  /// we don't burn battery on a garbage frame.
  ///
  /// Returns `Right(true)` when the image is good enough to feed the
  /// classifier; `Right(false)` when the operator should retake. Hard
  /// failures (decode crash, etc.) come back as `Left(Failure)`.
  Future<Either<Failure, bool>> validateImage(CapturedImage image);

  /// Runs the on-device classifier + nutrition lookup + scoring pipeline
  /// for [request]. The repository is responsible for preprocessing,
  /// invoking the TFLite runner, mapping labels into the food catalog,
  /// and bundling the [`ScanResult`].
  ///
  /// Long-running: wire this to a Future, not a stream — callers who
  /// want progress drive a "stage" provider in the controller.
  Future<Either<Failure, ScanResult>> analyze(ScanRequest request);

  /// Hot stream of every [ScanResult] produced in this app session.
  /// Used by the history feature in Phase 7 and by the scan-list
  /// preview on the home screen. Always emits the full in-memory
  /// history on first listen so late subscribers don't miss past
  /// scans.
  Stream<List<ScanResult>> watchHistory();

  /// Returns the in-memory history snapshot. Used when wiring the
  /// "kembali ke daftar" CTA so the page doesn't have to await a
  /// stream tick.
  Future<Either<Failure, List<ScanResult>>> loadHistory();
}
