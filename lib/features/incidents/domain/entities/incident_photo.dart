// MBGTrack — IncidentPhoto.
//
// Evidence attachment for an incident report. Phase 6 keeps the model
// narrow on purpose: a Cloud Storage reference + display URL + lightweight
// metadata. The upload pipeline (mock in Phase 6, Cloud Storage in
// Phase 7+) lives in `incidents/data/datasources` so the domain stays
// SDK-free.

import 'package:equatable/equatable.dart';

class IncidentPhoto extends Equatable {
  const IncidentPhoto({
    required this.id,
    required this.storagePath,
    required this.uploadedAt,
    this.previewUrl,
    this.width,
    this.height,
    this.bytes,
    this.caption,
  });

  /// Stable id within the incident. Reused as the Firestore subdoc id
  /// once the doc lands in `incidents/{id}/photos/{photoId}`.
  final String id;

  /// Cloud Storage path under
  /// `/{orgPath}/{yyyy}/{MM}/{dd}/incidents/{incidentId}/{photoId}.jpg`
  /// per architecture §7.5. Phase 6's mock uses an `mock://` scheme so
  /// the UI never accidentally network-fetches a placeholder.
  final String storagePath;

  /// Optional pre-signed download URL the UI can render directly. Phase
  /// 7's storage adapter materializes this from `storagePath`.
  final String? previewUrl;

  final DateTime uploadedAt;

  /// Pixel dimensions if known (used for grid aspect ratio).
  final int? width;
  final int? height;

  /// Optional in-memory bytes for the create-report preview before the
  /// real upload completes. Cleared on the wire DTO.
  final List<int>? bytes;

  /// Optional caption (rare; kept for parity with the architecture's
  /// audit event shape).
  final String? caption;

  @override
  List<Object?> get props => <Object?>[
        id,
        storagePath,
        previewUrl,
        uploadedAt,
        width,
        height,
        bytes?.length,
        caption,
      ];
}
