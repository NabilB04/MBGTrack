// MBGTrack — AI Food Scanner: CapturedImage.
//
// Lightweight value object for the in-memory camera capture passed
// from the camera page → preview page → repository → preprocessor.
// Holds bytes + metadata; never the camera plugin's CameraImage type
// so the domain stays Flutter/SDK free.

import 'package:equatable/equatable.dart';

class CapturedImage extends Equatable {
  const CapturedImage({
    required this.bytes,
    required this.width,
    required this.height,
    required this.format,
    required this.capturedAt,
    this.fileUri,
    this.deviceOrientation = 0,
  });

  /// Raw bytes (JPEG when captured by `CameraController.takePicture()`,
  /// or PNG when the user picked from gallery).
  final List<int> bytes;

  /// Display dimensions in pixels.
  final int width;
  final int height;

  /// `image/jpeg` or `image/png`.
  final String format;

  /// Local capture time (device clock).
  final DateTime capturedAt;

  /// Optional file URI when the camera plugin saved the bytes to disk.
  /// Useful for the cloud-verification path (architecture §12.4 — we
  /// upload the file rather than re-encoding bytes).
  final String? fileUri;

  /// Sensor orientation in degrees, 0/90/180/270. Used by the
  /// preprocessor to rotate to upright before inference.
  final int deviceOrientation;

  /// Approximate size in kilobytes for the upload budget check
  /// (architecture §13.2 — capture at 1280px long-edge).
  int get sizeKb => bytes.length ~/ 1024;

  @override
  List<Object?> get props => <Object?>[
        bytes.length, // identity not equality on payload
        width,
        height,
        format,
        capturedAt,
        fileUri,
        deviceOrientation,
      ];
}
