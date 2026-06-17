// MBGTrack — IncidentEvent (timeline entry).
//
// Append-only audit-shaped log of state transitions on an incident.
// Mirrors `auditEvents/{id}` in spirit (architecture §7.3) but lives
// inside the incident itself as `incidents/{id}/timeline/{eventId}` so
// the detail page can render the workflow without a second query.
//
// Phase 6 ships the kinds the brief calls for; Phase 7 layers in
// notification + sync events when the outbox queue lands.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';

enum IncidentEventKind {
  /// Initial submission. The first event on every incident.
  reported,

  /// Triager moved the incident from `pending` → `verified`.
  verified,

  /// Triager moved the incident → `resolved` (with optional note).
  resolved,

  /// Triager moved the incident → `rejected` (with optional reason).
  rejected,

  /// Reporter or triager attached an extra photo / comment after the
  /// initial submission.
  commented,

  /// Reporter or triager updated severity (rare; logged for audit).
  severityChanged;

  String get wire {
    switch (this) {
      case IncidentEventKind.reported:
        return 'reported';
      case IncidentEventKind.verified:
        return 'verified';
      case IncidentEventKind.resolved:
        return 'resolved';
      case IncidentEventKind.rejected:
        return 'rejected';
      case IncidentEventKind.commented:
        return 'commented';
      case IncidentEventKind.severityChanged:
        return 'severity_changed';
    }
  }

  static IncidentEventKind? fromWire(String? wire) {
    switch (wire) {
      case 'reported':
        return IncidentEventKind.reported;
      case 'verified':
        return IncidentEventKind.verified;
      case 'resolved':
        return IncidentEventKind.resolved;
      case 'rejected':
        return IncidentEventKind.rejected;
      case 'commented':
        return IncidentEventKind.commented;
      case 'severity_changed':
        return IncidentEventKind.severityChanged;
      default:
        return null;
    }
  }

  String get displayName {
    switch (this) {
      case IncidentEventKind.reported:
        return 'Dilaporkan';
      case IncidentEventKind.verified:
        return 'Terverifikasi';
      case IncidentEventKind.resolved:
        return 'Diselesaikan';
      case IncidentEventKind.rejected:
        return 'Ditolak';
      case IncidentEventKind.commented:
        return 'Komentar baru';
      case IncidentEventKind.severityChanged:
        return 'Tingkat keparahan diperbarui';
    }
  }
}

class IncidentEvent extends Equatable {
  const IncidentEvent({
    required this.id,
    required this.incidentId,
    required this.kind,
    required this.actorId,
    required this.actorDisplayName,
    required this.actorRoleLabel,
    required this.occurredAt,
    this.fromStatus,
    this.toStatus,
    this.note,
  });

  final String id;
  final String incidentId;
  final IncidentEventKind kind;

  /// `users/{userId}` of the person who emitted the event.
  final String actorId;

  /// Snapshot of the actor's display name at event time so the timeline
  /// stays correct even if the user record later changes.
  final String actorDisplayName;

  /// Snapshot of the actor's role label (e.g., "SPPG Manager").
  final String actorRoleLabel;

  final DateTime occurredAt;

  /// Set when [kind] is a status transition.
  final IncidentStatus? fromStatus;
  final IncidentStatus? toStatus;

  /// Free-text note attached to the transition (Phase 6 surfaces it on
  /// the timeline; the create-report flow always emits a `reported`
  /// event with the description as note).
  final String? note;

  @override
  List<Object?> get props => <Object?>[
        id,
        incidentId,
        kind,
        actorId,
        actorDisplayName,
        actorRoleLabel,
        occurredAt,
        fromStatus,
        toStatus,
        note,
      ];
}
