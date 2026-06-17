// MBGTrack — AI Food Scanner: ScanRequest.
//
// What the camera page hands to the repository: which beneficiary cohort
// to score against, which menu plan / batch the scan belongs to, and the
// captured image. Phase 5 keeps the request narrow on purpose; cloud
// verification + audit metadata land in Phase 7 along with the sync
// engine (architecture §6.5 + §12.4).

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';

enum ScanSource {
  /// Captured via the camera page in this app session.
  liveCapture,

  /// Picked from the device gallery (architecture §12.8 fallback path).
  gallery;

  String get wire {
    switch (this) {
      case ScanSource.liveCapture:
        return 'live_capture';
      case ScanSource.gallery:
        return 'gallery';
    }
  }
}

class ScanRequest extends Equatable {
  const ScanRequest({
    required this.image,
    required this.ageBand,
    required this.source,
    this.batchId,
    this.menuId,
    this.expectedFoodCatalogIds = const <String>[],
    this.deviceId,
    this.geo,
    this.locale = 'id-ID',
  });

  /// Captured plate image.
  final CapturedImage image;

  /// Beneficiary cohort that drives the AKG target. Resolved from the
  /// active session by the controller.
  final AgeBand ageBand;

  final ScanSource source;

  /// `cookingBatches/{batchId}` when the scan is a production checkpoint
  /// (architecture §6.5 cooking workflow).
  final String? batchId;

  /// `menuPlans/{menuId}` when the scan is verifying a planned menu.
  final String? menuId;

  /// Hint list of foods the planner expected on the plate. Improves
  /// classifier accuracy — when the model is uncertain the matcher
  /// favors expected items.
  final List<String> expectedFoodCatalogIds;

  /// Local device id (architecture §8.1 device binding) for the audit
  /// event. Optional in Phase 5.
  final String? deviceId;

  /// Lat/lng pair if location services granted. Used by §12.7 anti-fraud
  /// heuristics in Phase 7+.
  final ScanGeo? geo;

  /// BCP-47 locale; affects label translation when the catalog has
  /// alternate names.
  final String locale;

  @override
  List<Object?> get props => <Object?>[
        image,
        ageBand,
        source,
        batchId,
        menuId,
        expectedFoodCatalogIds,
        deviceId,
        geo,
        locale,
      ];
}

class ScanGeo extends Equatable {
  const ScanGeo({required this.lat, required this.lng, this.accuracyM});

  final double lat;
  final double lng;
  final double? accuracyM;

  @override
  List<Object?> get props => <Object?>[lat, lng, accuracyM];
}
