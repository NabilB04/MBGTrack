// MBGTrack — Incident status workflow validator.
//
// Single source of truth for which transitions are legal. The repository
// runs `assertCanTransition` before mutating state; the controller reads
// `allowedTransitions` to render only the buttons the active user can
// actually trigger.
//
// Allowed transitions:
//
//   pending → verified | rejected
//   verified → resolved | rejected
//   resolved (terminal)
//   rejected (terminal)

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';
import 'package:mbgtrack/features/incidents/domain/incident_failures.dart';

/// All transitions the workflow accepts in Phase 6.
const Map<IncidentStatus, Set<IncidentStatus>> _transitions =
    <IncidentStatus, Set<IncidentStatus>>{
  IncidentStatus.pending: <IncidentStatus>{
    IncidentStatus.verified,
    IncidentStatus.rejected,
  },
  IncidentStatus.verified: <IncidentStatus>{
    IncidentStatus.resolved,
    IncidentStatus.rejected,
  },
  IncidentStatus.resolved: <IncidentStatus>{},
  IncidentStatus.rejected: <IncidentStatus>{},
};

/// Returns the statuses [from] is allowed to transition to.
Set<IncidentStatus> allowedTransitions(IncidentStatus from) {
  return _transitions[from] ?? const <IncidentStatus>{};
}

/// True when [from] → [to] is legal.
bool canTransition(IncidentStatus from, IncidentStatus to) {
  return allowedTransitions(from).contains(to);
}

/// Asserts that [from] → [to] is legal, returning a [Failure] otherwise.
/// Used by the repository as a guard before mutating state.
Either<Failure, Unit> assertCanTransition(
  IncidentStatus from,
  IncidentStatus to,
) {
  if (canTransition(from, to)) {
    return const Right<Failure, Unit>(unit);
  }
  return Left<Failure, Unit>(
    IncidentInvalidTransitionFailure(
      message:
          'Transisi ${from.wire} → ${to.wire} tidak diizinkan oleh workflow.',
      code: 'incidents/invalid-transition',
    ),
  );
}
