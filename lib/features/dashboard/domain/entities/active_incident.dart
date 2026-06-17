// MBGTrack — Active Incident card entity.
//
// Surfaces the most pressing incident in scope (anomaly, hygiene block,
// distribution delay). Phase 6 (Incident Monitoring) replaces the mock
// data with the real anomaly center feed.

import 'package:equatable/equatable.dart';

enum IncidentSeverity {
  info,
  warning,
  major,
  critical;

  bool get isActionable =>
      this == IncidentSeverity.major || this == IncidentSeverity.critical;
}

enum IncidentCategory {
  hygiene,
  distributionDelay,
  reconciliationMismatch,
  fraudSignal,
  feedbackComplaint,
  other,
}

class ActiveIncident extends Equatable {
  const ActiveIncident({
    required this.id,
    required this.severity,
    required this.category,
    required this.title,
    required this.description,
    required this.openCount,
    required this.openedAt,
    required this.scopeLabel,
    this.assigneeName,
  });

  final String id;
  final IncidentSeverity severity;
  final IncidentCategory category;
  final String title;
  final String description;

  /// Total open incidents in the scope; the card highlights the worst one
  /// and shows this count for context.
  final int openCount;

  final DateTime openedAt;

  /// Human-readable scope label, e.g. "SPPG Bandung Utara 1".
  final String scopeLabel;

  final String? assigneeName;

  @override
  List<Object?> get props => <Object?>[
        id,
        severity,
        category,
        title,
        description,
        openCount,
        openedAt,
        scopeLabel,
        assigneeName,
      ];
}
