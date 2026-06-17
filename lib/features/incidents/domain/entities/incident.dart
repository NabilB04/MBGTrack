// MBGTrack — Incident (aggregate root).
//
// Represents a single `incidents/{id}` document. Phase 6 keeps the
// shape narrow on purpose:
//
//   - identity + scope (orgPath / sppg / school / beneficiary),
//   - what (category + severity + title + description),
//   - when (occurredAt + reportedAt),
//   - who (reporter snapshot),
//   - status workflow (current status + assignee + lastTransitionAt),
//   - optional anchors to operational records (batchId, distributionId,
//     menuId),
//   - photo evidence + timeline,
//   - audit-friendly counters.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/incidents/domain/entities/incident_category.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_event.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_photo.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';

class Incident extends Equatable {
  const Incident({
    required this.id,
    required this.orgPath,
    required this.category,
    required this.severity,
    required this.status,
    required this.title,
    required this.description,
    required this.reporterId,
    required this.reporterDisplayName,
    required this.reporterRoleLabel,
    required this.reportedAt,
    required this.lastTransitionAt,
    this.sppgId,
    this.schoolId,
    this.beneficiaryId,
    this.batchId,
    this.distributionId,
    this.menuId,
    this.assigneeId,
    this.assigneeDisplayName,
    this.occurredAt,
    this.affectedPortions,
    this.photos = const <IncidentPhoto>[],
    this.timeline = const <IncidentEvent>[],
    this.commentCount = 0,
  });

  final String id;

  /// Materialized org path (architecture §7.1 sharding key + §8.3
  /// security rule pattern).
  final String orgPath;

  final IncidentCategory category;
  final IncidentSeverity severity;
  final IncidentStatus status;

  final String title;
  final String description;

  /// Snapshot of the reporter at submission time (architecture §7.3
  /// auditEvents pattern — denormalize identity so the audit log stays
  /// correct even if the user later changes name).
  final String reporterId;
  final String reporterDisplayName;
  final String reporterRoleLabel;

  /// When the report was submitted.
  final DateTime reportedAt;

  /// When the last status transition occurred. Used for SLA tracking.
  final DateTime lastTransitionAt;

  /// Operational anchors (architecture §6.4 procurement, §6.5 cooking,
  /// §6.7 distribution — incidents almost always link back to one or
  /// more of these).
  final String? sppgId;
  final String? schoolId;
  final String? beneficiaryId;
  final String? batchId;
  final String? distributionId;
  final String? menuId;

  /// Triager currently owning the incident.
  final String? assigneeId;
  final String? assigneeDisplayName;

  /// When the issue actually happened (may predate reportedAt).
  final DateTime? occurredAt;

  /// Number of meal portions affected (most relevant for missing-meals
  /// + late-delivery).
  final int? affectedPortions;

  final List<IncidentPhoto> photos;

  /// Newest-first timeline (`reported` is always the last entry).
  final List<IncidentEvent> timeline;

  final int commentCount;

  /// True when the workflow is closed (resolved / rejected). Drives
  /// list-page filters and detail-page action visibility.
  bool get isClosed => status.isTerminal;

  /// Convenience: latest event in the timeline.
  IncidentEvent? get latestEvent =>
      timeline.isEmpty ? null : timeline.first;

  @override
  List<Object?> get props => <Object?>[
        id,
        orgPath,
        category,
        severity,
        status,
        title,
        description,
        reporterId,
        reporterDisplayName,
        reporterRoleLabel,
        reportedAt,
        lastTransitionAt,
        sppgId,
        schoolId,
        beneficiaryId,
        batchId,
        distributionId,
        menuId,
        assigneeId,
        assigneeDisplayName,
        occurredAt,
        affectedPortions,
        photos,
        timeline,
        commentCount,
      ];
}
