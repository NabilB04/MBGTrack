// MBGTrack — Incident DTO.
//
// Wire shape for `incidents/{id}` (architecture §7.2 reserved
// collection). Pure data — no domain or Firestore SDK imports.
//
// Fields mirror the architecture's "auditEvent + denormalized actor
// snapshot" pattern (§7.3): identity is duplicated into the doc so the
// audit log stays correct even when user records change later.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/incidents/data/dtos/incident_event_dto.dart';
import 'package:mbgtrack/features/incidents/data/dtos/incident_photo_dto.dart';

class IncidentDto extends Equatable {
  const IncidentDto({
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
    this.photos = const <IncidentPhotoDto>[],
    this.timeline = const <IncidentEventDto>[],
    this.commentCount = 0,
  });

  final String id;
  final String orgPath;

  /// Wire strings for [IncidentCategory] / [IncidentSeverity] /
  /// [IncidentStatus].
  final String category;
  final String severity;
  final String status;

  final String title;
  final String description;

  final String reporterId;
  final String reporterDisplayName;
  final String reporterRoleLabel;

  /// Epoch milliseconds.
  final int reportedAt;
  final int lastTransitionAt;

  final String? sppgId;
  final String? schoolId;
  final String? beneficiaryId;
  final String? batchId;
  final String? distributionId;
  final String? menuId;

  final String? assigneeId;
  final String? assigneeDisplayName;

  final int? occurredAt;
  final int? affectedPortions;

  final List<IncidentPhotoDto> photos;
  final List<IncidentEventDto> timeline;
  final int commentCount;

  factory IncidentDto.fromJson(Map<String, dynamic> json) {
    return IncidentDto(
      id: json['id'] as String,
      orgPath: json['orgPath'] as String? ?? '/',
      category: json['category'] as String? ?? 'food_quality',
      severity: json['severity'] as String? ?? 'warning',
      status: json['status'] as String? ?? 'pending',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      reporterId: json['reporterId'] as String? ?? '',
      reporterDisplayName: json['reporterDisplayName'] as String? ?? '',
      reporterRoleLabel: json['reporterRoleLabel'] as String? ?? '',
      reportedAt: (json['reportedAt'] as num?)?.toInt() ?? 0,
      lastTransitionAt: (json['lastTransitionAt'] as num?)?.toInt() ?? 0,
      sppgId: json['sppgId'] as String?,
      schoolId: json['schoolId'] as String?,
      beneficiaryId: json['beneficiaryId'] as String?,
      batchId: json['batchId'] as String?,
      distributionId: json['distributionId'] as String?,
      menuId: json['menuId'] as String?,
      assigneeId: json['assigneeId'] as String?,
      assigneeDisplayName: json['assigneeDisplayName'] as String?,
      occurredAt: (json['occurredAt'] as num?)?.toInt(),
      affectedPortions: (json['affectedPortions'] as num?)?.toInt(),
      photos: (json['photos'] as List?)
              ?.whereType<Map>()
              .map(
                (Map e) => IncidentPhotoDto.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList(growable: false) ??
          const <IncidentPhotoDto>[],
      timeline: (json['timeline'] as List?)
              ?.whereType<Map>()
              .map(
                (Map e) => IncidentEventDto.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList(growable: false) ??
          const <IncidentEventDto>[],
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'orgPath': orgPath,
        'category': category,
        'severity': severity,
        'status': status,
        'title': title,
        'description': description,
        'reporterId': reporterId,
        'reporterDisplayName': reporterDisplayName,
        'reporterRoleLabel': reporterRoleLabel,
        'reportedAt': reportedAt,
        'lastTransitionAt': lastTransitionAt,
        if (sppgId != null) 'sppgId': sppgId,
        if (schoolId != null) 'schoolId': schoolId,
        if (beneficiaryId != null) 'beneficiaryId': beneficiaryId,
        if (batchId != null) 'batchId': batchId,
        if (distributionId != null) 'distributionId': distributionId,
        if (menuId != null) 'menuId': menuId,
        if (assigneeId != null) 'assigneeId': assigneeId,
        if (assigneeDisplayName != null)
          'assigneeDisplayName': assigneeDisplayName,
        if (occurredAt != null) 'occurredAt': occurredAt,
        if (affectedPortions != null) 'affectedPortions': affectedPortions,
        if (photos.isNotEmpty)
          'photos': photos.map((IncidentPhotoDto p) => p.toJson()).toList(),
        if (timeline.isNotEmpty)
          'timeline':
              timeline.map((IncidentEventDto e) => e.toJson()).toList(),
        'commentCount': commentCount,
      };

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
