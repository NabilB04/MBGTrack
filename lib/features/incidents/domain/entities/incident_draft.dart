// MBGTrack — IncidentDraft.
//
// Form-side value object for the create-report multi-step flow. The
// controller mutates this as the operator fills the wizard; once the
// draft is submitted it's mapped onto the wire DTO + posted via the
// repository. Keeping the draft in the domain layer (rather than the
// controller's private state) lets us share validation between the
// controller, the data layer, and tests.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/incidents/domain/entities/incident_category.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_photo.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';

class IncidentDraft extends Equatable {
  const IncidentDraft({
    this.category,
    this.severity = IncidentSeverity.warning,
    this.title = '',
    this.description = '',
    this.photos = const <IncidentPhoto>[],
    this.batchId,
    this.distributionId,
    this.menuId,
    this.schoolId,
    this.occurredAt,
    this.affectedPortions,
  });

  /// `null` while the operator is on the category step.
  final IncidentCategory? category;

  /// Defaults to `warning` (the most common pick for first-time
  /// reporters); the form lets them bump it before submission.
  final IncidentSeverity severity;

  final String title;
  final String description;

  /// Working set of photos. The create-report flow keeps in-memory bytes
  /// here; the repository's `uploadPhoto` step swaps each entry for the
  /// CloudStorage-backed one once Phase 7's adapter lands.
  final List<IncidentPhoto> photos;

  /// Optional anchors to operational data so the triager can pivot to
  /// the linked record (Phase 7 wires deep links).
  final String? batchId;
  final String? distributionId;
  final String? menuId;
  final String? schoolId;

  /// When the issue actually occurred. Defaults to "now" at submission
  /// time if the operator doesn't pick a value.
  final DateTime? occurredAt;

  /// For the missing-meals + late-delivery categories: how many portions
  /// were impacted. Optional but heavily encouraged.
  final int? affectedPortions;

  IncidentDraft copyWith({
    IncidentCategory? category,
    bool clearCategory = false,
    IncidentSeverity? severity,
    String? title,
    String? description,
    List<IncidentPhoto>? photos,
    String? batchId,
    bool clearBatchId = false,
    String? distributionId,
    bool clearDistributionId = false,
    String? menuId,
    bool clearMenuId = false,
    String? schoolId,
    bool clearSchoolId = false,
    DateTime? occurredAt,
    bool clearOccurredAt = false,
    int? affectedPortions,
    bool clearAffectedPortions = false,
  }) {
    return IncidentDraft(
      category: clearCategory ? null : (category ?? this.category),
      severity: severity ?? this.severity,
      title: title ?? this.title,
      description: description ?? this.description,
      photos: photos ?? this.photos,
      batchId: clearBatchId ? null : (batchId ?? this.batchId),
      distributionId:
          clearDistributionId ? null : (distributionId ?? this.distributionId),
      menuId: clearMenuId ? null : (menuId ?? this.menuId),
      schoolId: clearSchoolId ? null : (schoolId ?? this.schoolId),
      occurredAt: clearOccurredAt ? null : (occurredAt ?? this.occurredAt),
      affectedPortions: clearAffectedPortions
          ? null
          : (affectedPortions ?? this.affectedPortions),
    );
  }

  /// True when the draft has the minimum data the repository requires
  /// (category + non-empty title + non-empty description).
  bool get isReadyToSubmit =>
      category != null &&
      title.trim().length >= 4 &&
      description.trim().length >= 10;

  /// Field-level validation errors keyed by form field name. Empty when
  /// the draft is good. The create-report page renders these inline.
  Map<String, String> get errors {
    final out = <String, String>{};
    if (category == null) {
      out['category'] = 'Pilih kategori laporan.';
    }
    if (title.trim().length < 4) {
      out['title'] = 'Judul minimal 4 karakter.';
    }
    if (description.trim().length < 10) {
      out['description'] = 'Deskripsi minimal 10 karakter.';
    }
    if (affectedPortions != null && affectedPortions! < 0) {
      out['affectedPortions'] = 'Jumlah porsi tidak boleh negatif.';
    }
    return out;
  }

  @override
  List<Object?> get props => <Object?>[
        category,
        severity,
        title,
        description,
        photos,
        batchId,
        distributionId,
        menuId,
        schoolId,
        occurredAt,
        affectedPortions,
      ];
}
