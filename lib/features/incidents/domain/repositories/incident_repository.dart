// MBGTrack — IncidentRepository contract.
//
// Pure-Dart domain interface for the incidents bounded context. Phase 6
// ships a mock implementation that holds incidents in memory and emits
// stream updates whenever the workflow advances; Phase 7 swaps in the
// Firestore-backed repo (architecture §7.2 — `incidents/{id}` collection)
// without touching this contract.
//
// Every fallible boundary returns `Either<Failure, T>`.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_category.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_draft.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_photo.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';

class IncidentListFilter {
  const IncidentListFilter({
    this.statuses = const <IncidentStatus>{},
    this.categories = const <IncidentCategory>{},
    this.severities = const <IncidentSeverity>{},
    this.assigneeId,
    this.reporterId,
    this.from,
    this.to,
    this.searchQuery,
  });

  /// Empty set means "all statuses".
  final Set<IncidentStatus> statuses;
  final Set<IncidentCategory> categories;
  final Set<IncidentSeverity> severities;

  final String? assigneeId;
  final String? reporterId;

  /// Inclusive `reportedAt` window.
  final DateTime? from;
  final DateTime? to;

  /// Free-text query matched against title + description (case-insensitive).
  final String? searchQuery;

  bool get isEmpty =>
      statuses.isEmpty &&
      categories.isEmpty &&
      severities.isEmpty &&
      assigneeId == null &&
      reporterId == null &&
      from == null &&
      to == null &&
      (searchQuery == null || searchQuery!.trim().isEmpty);
}

abstract interface class IncidentRepository {
  /// Hot stream of incidents matching [scope] + [filter]. Sorted
  /// `reportedAt` desc. Errors during streaming surface as `Left`.
  Stream<Either<Failure, List<Incident>>> watchList({
    required IncidentScope scope,
    IncidentListFilter filter,
  });

  /// One-shot snapshot for the same query. Used by warm-start so the
  /// list page paints before the live stream emits.
  Future<Either<Failure, List<Incident>>> loadList({
    required IncidentScope scope,
    IncidentListFilter filter,
  });

  /// Single-incident stream keyed by id. The detail page subscribes so
  /// timeline updates appear in real time.
  Stream<Either<Failure, Incident>> watchById({
    required IncidentScope scope,
    required String incidentId,
  });

  /// Single-incident one-shot. Used by the detail page's pull-to-refresh.
  Future<Either<Failure, Incident>> loadById({
    required IncidentScope scope,
    required String incidentId,
  });

  /// Persists a brand-new incident from [draft] and seeds the timeline
  /// with a `reported` event. Caller passes the active [session] so the
  /// repo can stamp reporter identity without re-reading the auth state.
  Future<Either<Failure, Incident>> createIncident({
    required IncidentScope scope,
    required AuthSession session,
    required IncidentDraft draft,
  });

  /// Drives the workflow forward (`pending → verified`,
  /// `verified → resolved`, etc.). Emits an [IncidentEvent] in the
  /// timeline + bumps `lastTransitionAt`.
  Future<Either<Failure, Incident>> transitionStatus({
    required IncidentScope scope,
    required AuthSession session,
    required String incidentId,
    required IncidentStatus next,
    String? note,
  });

  /// Adds a free-text comment to the timeline without changing status.
  Future<Either<Failure, Incident>> addComment({
    required IncidentScope scope,
    required AuthSession session,
    required String incidentId,
    required String note,
  });

  /// Uploads [photoBytes] for the incident and returns the materialized
  /// [IncidentPhoto] (with Cloud Storage path + display URL once Phase 7
  /// wires the real adapter; in Phase 6 the mock returns an in-memory
  /// reference).
  Future<Either<Failure, IncidentPhoto>> uploadPhoto({
    required IncidentScope scope,
    required AuthSession session,
    required String incidentId,
    required List<int> photoBytes,
    String? mimeType,
  });
}
