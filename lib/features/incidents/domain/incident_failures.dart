// MBGTrack — Incident feature failures.
//
// Specialization of core/error/failure.dart for the incidents bounded
// context. Surface kept narrow on purpose so the UI can route between
// "user can fix this" and "system is unhappy" with a single switch.

import 'package:mbgtrack/core/error/failure.dart';

/// Caller asked for an incident id that no longer exists (deleted or
/// outside their scope after a role change).
class IncidentNotFoundFailure extends Failure {
  const IncidentNotFoundFailure({super.message, super.code, super.cause});
}

/// Caller's role / orgPath cannot read or modify this incident. The
/// server enforces this; the client surfaces it with an incident-specific
/// code so security telemetry can aggregate.
class IncidentScopeForbiddenFailure extends Failure {
  const IncidentScopeForbiddenFailure({
    super.message,
    super.code,
    super.cause,
  });
}

/// Submitted draft failed validation (missing category, too-short
/// description, etc.). The create-report controller surfaces this inline
/// rather than as a snackbar.
class IncidentValidationFailure extends Failure {
  const IncidentValidationFailure({super.message, super.code, super.cause});
}

/// Caller tried to drive an illegal status transition (e.g.,
/// `resolved` → `pending`). Phase 6's workflow validator emits this; the
/// detail page hides the relevant action button to prevent it from
/// reaching production.
class IncidentInvalidTransitionFailure extends Failure {
  const IncidentInvalidTransitionFailure({
    super.message,
    super.code,
    super.cause,
  });
}

/// Photo upload failed (network, storage quota, content rejected by the
/// virus scanner once Phase 7's Cloud Storage adapter lands). The
/// create-report flow surfaces this on the photo tile so the rest of
/// the form data isn't lost.
class IncidentPhotoUploadFailure extends Failure {
  const IncidentPhotoUploadFailure({super.message, super.code, super.cause});
}
