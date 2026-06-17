// MBGTrack — Menu feature failures.
//
// Specialization of core/error/failure.dart for the menu bounded context.
// Surface kept narrow on purpose: the screens decide between "soft retry"
// and "hard empty state" by inspecting the type, not the code string.

import 'package:mbgtrack/core/error/failure.dart';

/// Caller asked for a menu / period that has no document yet.
/// Common case for early adopters: SPPG hasn't published this week's plan.
class MenuNotFoundFailure extends Failure {
  const MenuNotFoundFailure({super.message, super.code, super.cause});
}

/// AKG rule set is missing for the requested age band / region. The
/// validator can't score the menu without it. Surfaced as a hard failure
/// because publishing without scoring would break audit invariants.
class AkgRuleMissingFailure extends Failure {
  const AkgRuleMissingFailure({super.message, super.code, super.cause});
}

/// Caller's role / orgPath cannot read this menu (e.g., parent trying to
/// reach a foreign SPPG). The server enforces this; the client surfaces
/// it with a menu-specific code so security telemetry can aggregate.
class MenuScopeForbiddenFailure extends Failure {
  const MenuScopeForbiddenFailure({super.message, super.code, super.cause});
}

/// Submitted menu rejected the validator (missing item, bad portion, etc.).
/// Returned by `submitMenuDraft` use case in Phase 4.5+.
class MenuValidationFailure extends Failure {
  const MenuValidationFailure({super.message, super.code, super.cause});
}
