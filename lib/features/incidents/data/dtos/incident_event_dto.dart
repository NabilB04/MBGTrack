// MBGTrack — IncidentEvent DTO.
//
// Wire shape for `incidents/{id}/timeline/{eventId}` (architecture §7.2
// auditEvents pattern, scoped to a parent incident). Pure data — no
// domain or Firestore SDK imports — so the same DTO serves the local
// outbox cache.

import 'package:equatable/equatable.dart';

class IncidentEventDto extends Equatable {
  const IncidentEventDto({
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

  /// Wire string for [IncidentEventKind].
  final String kind;

  final String actorId;
  final String actorDisplayName;
  final String actorRoleLabel;

  /// Epoch milliseconds.
  final int occurredAt;

  /// Wire strings for [IncidentStatus] when the event is a transition.
  final String? fromStatus;
  final String? toStatus;

  final String? note;

  factory IncidentEventDto.fromJson(Map<String, dynamic> json) {
    return IncidentEventDto(
      id: json['id'] as String,
      incidentId: json['incidentId'] as String,
      kind: json['kind'] as String? ?? 'reported',
      actorId: json['actorId'] as String? ?? '',
      actorDisplayName: json['actorDisplayName'] as String? ?? '',
      actorRoleLabel: json['actorRoleLabel'] as String? ?? '',
      occurredAt: (json['occurredAt'] as num?)?.toInt() ?? 0,
      fromStatus: json['fromStatus'] as String?,
      toStatus: json['toStatus'] as String?,
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'incidentId': incidentId,
        'kind': kind,
        'actorId': actorId,
        'actorDisplayName': actorDisplayName,
        'actorRoleLabel': actorRoleLabel,
        'occurredAt': occurredAt,
        if (fromStatus != null) 'fromStatus': fromStatus,
        if (toStatus != null) 'toStatus': toStatus,
        if (note != null) 'note': note,
      };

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
