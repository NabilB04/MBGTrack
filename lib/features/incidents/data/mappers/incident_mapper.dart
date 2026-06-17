// MBGTrack — Incident mappers.
//
// Convert between wire DTOs and domain entities. Keeping this layer
// separate from the repository (mock or Firestore-backed) means the
// outbox / local cache can serialize the same DTOs without dragging in
// SDK types.

import 'package:mbgtrack/features/incidents/data/dtos/incident_dto.dart';
import 'package:mbgtrack/features/incidents/data/dtos/incident_event_dto.dart';
import 'package:mbgtrack/features/incidents/data/dtos/incident_photo_dto.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_category.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_event.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_photo.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';

DateTime _epoch(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

IncidentPhoto incidentPhotoFromDto(IncidentPhotoDto dto) {
  return IncidentPhoto(
    id: dto.id,
    storagePath: dto.storagePath,
    uploadedAt: _epoch(dto.uploadedAt),
    previewUrl: dto.previewUrl,
    width: dto.width,
    height: dto.height,
    caption: dto.caption,
  );
}

IncidentPhotoDto incidentPhotoToDto(IncidentPhoto photo) {
  return IncidentPhotoDto(
    id: photo.id,
    storagePath: photo.storagePath,
    uploadedAt: photo.uploadedAt.millisecondsSinceEpoch,
    previewUrl: photo.previewUrl,
    width: photo.width,
    height: photo.height,
    caption: photo.caption,
  );
}

IncidentEvent incidentEventFromDto(IncidentEventDto dto) {
  return IncidentEvent(
    id: dto.id,
    incidentId: dto.incidentId,
    kind: IncidentEventKind.fromWire(dto.kind) ?? IncidentEventKind.commented,
    actorId: dto.actorId,
    actorDisplayName: dto.actorDisplayName,
    actorRoleLabel: dto.actorRoleLabel,
    occurredAt: _epoch(dto.occurredAt),
    fromStatus: IncidentStatus.fromWire(dto.fromStatus),
    toStatus: IncidentStatus.fromWire(dto.toStatus),
    note: dto.note,
  );
}

IncidentEventDto incidentEventToDto(IncidentEvent event) {
  return IncidentEventDto(
    id: event.id,
    incidentId: event.incidentId,
    kind: event.kind.wire,
    actorId: event.actorId,
    actorDisplayName: event.actorDisplayName,
    actorRoleLabel: event.actorRoleLabel,
    occurredAt: event.occurredAt.millisecondsSinceEpoch,
    fromStatus: event.fromStatus?.wire,
    toStatus: event.toStatus?.wire,
    note: event.note,
  );
}

Incident incidentFromDto(IncidentDto dto) {
  return Incident(
    id: dto.id,
    orgPath: dto.orgPath,
    category: IncidentCategory.fromWire(dto.category) ??
        IncidentCategory.foodQuality,
    severity: IncidentSeverity.fromWire(dto.severity) ??
        IncidentSeverity.warning,
    status: IncidentStatus.fromWire(dto.status) ?? IncidentStatus.pending,
    title: dto.title,
    description: dto.description,
    reporterId: dto.reporterId,
    reporterDisplayName: dto.reporterDisplayName,
    reporterRoleLabel: dto.reporterRoleLabel,
    reportedAt: _epoch(dto.reportedAt),
    lastTransitionAt: _epoch(dto.lastTransitionAt),
    sppgId: dto.sppgId,
    schoolId: dto.schoolId,
    beneficiaryId: dto.beneficiaryId,
    batchId: dto.batchId,
    distributionId: dto.distributionId,
    menuId: dto.menuId,
    assigneeId: dto.assigneeId,
    assigneeDisplayName: dto.assigneeDisplayName,
    occurredAt: dto.occurredAt == null ? null : _epoch(dto.occurredAt!),
    affectedPortions: dto.affectedPortions,
    photos: dto.photos.map(incidentPhotoFromDto).toList(growable: false),
    timeline:
        dto.timeline.map(incidentEventFromDto).toList(growable: false),
    commentCount: dto.commentCount,
  );
}

IncidentDto incidentToDto(Incident incident) {
  return IncidentDto(
    id: incident.id,
    orgPath: incident.orgPath,
    category: incident.category.wire,
    severity: incident.severity.wire,
    status: incident.status.wire,
    title: incident.title,
    description: incident.description,
    reporterId: incident.reporterId,
    reporterDisplayName: incident.reporterDisplayName,
    reporterRoleLabel: incident.reporterRoleLabel,
    reportedAt: incident.reportedAt.millisecondsSinceEpoch,
    lastTransitionAt: incident.lastTransitionAt.millisecondsSinceEpoch,
    sppgId: incident.sppgId,
    schoolId: incident.schoolId,
    beneficiaryId: incident.beneficiaryId,
    batchId: incident.batchId,
    distributionId: incident.distributionId,
    menuId: incident.menuId,
    assigneeId: incident.assigneeId,
    assigneeDisplayName: incident.assigneeDisplayName,
    occurredAt: incident.occurredAt?.millisecondsSinceEpoch,
    affectedPortions: incident.affectedPortions,
    photos:
        incident.photos.map(incidentPhotoToDto).toList(growable: false),
    timeline:
        incident.timeline.map(incidentEventToDto).toList(growable: false),
    commentCount: incident.commentCount,
  );
}
