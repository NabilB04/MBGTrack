// MBGTrack — Dashboard feature failures.
//
// Specialization of core/error/failure.dart for the dashboard bounded
// context. The dashboard reads from pre-aggregated projections
// (architecture §7.6) so the failure surface is narrower than write
// paths: missing projection, stale projection, or scope-not-allowed.

import 'package:mbgtrack/core/error/failure.dart';

/// The pre-aggregated projection for the requested scope is missing.
/// Typical causes: aggregation pipeline hasn't backfilled this org yet,
/// or the scope id refers to an unknown org unit.
class DashboardProjectionMissingFailure extends Failure {
  const DashboardProjectionMissingFailure({
    super.message,
    super.code,
    super.cause,
  });
}

/// The projection exists but is older than the freshness budget. The UI
/// can still show it with a "stale" banner, but use cases that demand
/// real-time accuracy (e.g., live ops console) treat this as a hard fail.
class DashboardStaleFailure extends Failure {
  const DashboardStaleFailure({super.message, super.code, super.cause});
}

/// Caller's role/orgPath does not authorize this dashboard scope. The
/// concrete check happens server-side; the client surfaces it as a
/// permission failure but with a dashboard-specific code so we can log
/// scope-mismatch attempts for the security dashboard (architecture §8.5).
class DashboardScopeForbiddenFailure extends Failure {
  const DashboardScopeForbiddenFailure({
    super.message,
    super.code,
    super.cause,
  });
}
