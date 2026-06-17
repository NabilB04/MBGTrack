// MBGTrack — Incident status.
//
// Workflow state for an incident report. Phase 6 ships the four-state
// machine called out in the brief:
//
//   pending   → just submitted, awaiting first triage
//   verified  → triager (SPPG manager / regional admin / auditor) has
//               reviewed and confirmed the report is real
//   resolved  → corrective action complete; closed positively
//   rejected  → triager dismissed (duplicate / out of scope / false report)
//
// Allowed transitions (encoded in `incident_status_workflow.dart`):
//
//   pending → verified | rejected
//   verified → resolved | rejected
//   resolved (terminal)
//   rejected (terminal)
//
// `terminal` flag lets the UI hide the action bar on closed records.

enum IncidentStatus {
  pending,
  verified,
  resolved,
  rejected;

  /// Stable wire string for Firestore.
  String get wire {
    switch (this) {
      case IncidentStatus.pending:
        return 'pending';
      case IncidentStatus.verified:
        return 'verified';
      case IncidentStatus.resolved:
        return 'resolved';
      case IncidentStatus.rejected:
        return 'rejected';
    }
  }

  static IncidentStatus? fromWire(String? wire) {
    switch (wire) {
      case 'pending':
        return IncidentStatus.pending;
      case 'verified':
        return IncidentStatus.verified;
      case 'resolved':
        return IncidentStatus.resolved;
      case 'rejected':
        return IncidentStatus.rejected;
      default:
        return null;
    }
  }

  String get displayName {
    switch (this) {
      case IncidentStatus.pending:
        return 'Menunggu';
      case IncidentStatus.verified:
        return 'Terverifikasi';
      case IncidentStatus.resolved:
        return 'Selesai';
      case IncidentStatus.rejected:
        return 'Ditolak';
    }
  }

  /// Closed states (no further transitions allowed). The detail page
  /// hides the action footer when this is true.
  bool get isTerminal =>
      this == IncidentStatus.resolved || this == IncidentStatus.rejected;
}

/// Severity is the headline triage signal — orthogonal to category and
/// chosen by the reporter. Maps onto the dashboard's
/// [`IncidentSeverity`](../../../dashboard/domain/entities/active_incident.dart:1)
/// scale so the home card can render incident counts without a second
/// taxonomy.
enum IncidentSeverity {
  /// Informational — captured for telemetry but not blocking.
  info,

  /// Soft SLA breach; warrants review but service continues.
  warning,

  /// Hard SLA breach or affects ≥1 school. SPPG manager must respond
  /// same-day.
  major,

  /// Multi-school impact, food-safety risk, or fraud signal. Regional
  /// admin / auditor escalation per architecture §6.10.
  critical;

  String get wire {
    switch (this) {
      case IncidentSeverity.info:
        return 'info';
      case IncidentSeverity.warning:
        return 'warning';
      case IncidentSeverity.major:
        return 'major';
      case IncidentSeverity.critical:
        return 'critical';
    }
  }

  static IncidentSeverity? fromWire(String? wire) {
    switch (wire) {
      case 'info':
        return IncidentSeverity.info;
      case 'warning':
        return IncidentSeverity.warning;
      case 'major':
        return IncidentSeverity.major;
      case 'critical':
        return IncidentSeverity.critical;
      default:
        return null;
    }
  }

  String get displayName {
    switch (this) {
      case IncidentSeverity.info:
        return 'Informasi';
      case IncidentSeverity.warning:
        return 'Peringatan';
      case IncidentSeverity.major:
        return 'Mayor';
      case IncidentSeverity.critical:
        return 'Kritis';
    }
  }
}
