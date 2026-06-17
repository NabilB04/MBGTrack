// MBGTrack — MockIncidentRepository.
//
// Phase 6 stand-in for the production scanner. Implements the full
// [IncidentRepository] contract on top of an in-memory store seeded with
// realistic fixtures. The same contract drives the Phase 7 swap to a
// Firestore + Cloud Storage backed repo (architecture §7.2 + §12.4
// outbox flow).
//
// Behavior modeled on the production target:
//   - watchList() emits the current snapshot synchronously and re-emits
//     whenever the workflow advances;
//   - createIncident / transitionStatus / addComment / uploadPhoto
//     mutate the store + push fresh snapshots to listeners;
//   - workflow transitions are gated by `assertCanTransition`;
//   - forbiddenRoles + missingRoles let tests force specific failure
//     branches.

import 'dart:async';

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/incidents/data/fixtures/incident_fixtures.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_draft.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_event.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_photo.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';
import 'package:mbgtrack/features/incidents/domain/incident_failures.dart';
import 'package:mbgtrack/features/incidents/domain/repositories/incident_repository.dart';
import 'package:mbgtrack/features/incidents/domain/usecases/incident_status_workflow.dart';

class MockIncidentRepository implements IncidentRepository {
  MockIncidentRepository({
    DateTime Function()? clock,
    Duration simulatedLatency = const Duration(milliseconds: 220),
    Set<UserRole> forbiddenRoles = const <UserRole>{},
    String orgPath = '/ID/JB/BDG/SPPG-001',
    String sppgId = 'org-sppg-001',
    bool seedFixtures = true,
  })  : _clock = clock ?? DateTime.now,
        _simulatedLatency = simulatedLatency,
        _forbiddenRoles = forbiddenRoles {
    if (seedFixtures) {
      for (final Incident i in buildMockIncidents(
        now: _clock(),
        orgPath: orgPath,
        sppgId: sppgId,
      )) {
        _incidents[i.id] = i;
      }
      _emitListSnapshot();
    }
  }

  final DateTime Function() _clock;
  final Duration _simulatedLatency;
  final Set<UserRole> _forbiddenRoles;

  final Map<String, Incident> _incidents = <String, Incident>{};
  final StreamController<List<Incident>> _listCtl =
      StreamController<List<Incident>>.broadcast();
  final Map<String, StreamController<Incident>> _detailCtls =
      <String, StreamController<Incident>>{};

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  @override
  Stream<Either<Failure, List<Incident>>> watchList({
    required IncidentScope scope,
    IncidentListFilter filter = const IncidentListFilter(),
  }) async* {
    final guard = _scopeGuard(scope);
    if (guard != null) {
      yield Left<Failure, List<Incident>>(guard);
      return;
    }
    yield Right<Failure, List<Incident>>(_filtered(scope, filter));
    await for (final List<Incident> _ in _listCtl.stream) {
      yield Right<Failure, List<Incident>>(_filtered(scope, filter));
    }
  }

  @override
  Future<Either<Failure, List<Incident>>> loadList({
    required IncidentScope scope,
    IncidentListFilter filter = const IncidentListFilter(),
  }) async {
    final guard = _scopeGuard(scope);
    if (guard != null) return Left<Failure, List<Incident>>(guard);
    await _delay();
    return Right<Failure, List<Incident>>(_filtered(scope, filter));
  }

  @override
  Stream<Either<Failure, Incident>> watchById({
    required IncidentScope scope,
    required String incidentId,
  }) async* {
    final guard = _scopeGuard(scope);
    if (guard != null) {
      yield Left<Failure, Incident>(guard);
      return;
    }
    final initial = _incidents[incidentId];
    if (initial == null) {
      yield Left<Failure, Incident>(
        IncidentNotFoundFailure(
          message: 'Incident $incidentId tidak ditemukan',
          code: 'incidents/not-found',
        ),
      );
      return;
    }
    if (!_visibleToScope(initial, scope)) {
      yield Left<Failure, Incident>(
        const IncidentScopeForbiddenFailure(
          message: 'Akses ke incident di luar lingkup ditolak.',
          code: 'incidents/scope-forbidden',
        ),
      );
      return;
    }
    yield Right<Failure, Incident>(initial);
    final ctl = _detailCtls.putIfAbsent(
      incidentId,
      () => StreamController<Incident>.broadcast(),
    );
    await for (final Incident next in ctl.stream) {
      yield Right<Failure, Incident>(next);
    }
  }

  @override
  Future<Either<Failure, Incident>> loadById({
    required IncidentScope scope,
    required String incidentId,
  }) async {
    final guard = _scopeGuard(scope);
    if (guard != null) return Left<Failure, Incident>(guard);
    await _delay();
    final i = _incidents[incidentId];
    if (i == null) {
      return Left<Failure, Incident>(
        IncidentNotFoundFailure(
          message: 'Incident $incidentId tidak ditemukan',
          code: 'incidents/not-found',
        ),
      );
    }
    if (!_visibleToScope(i, scope)) {
      return Left<Failure, Incident>(
        const IncidentScopeForbiddenFailure(
          message: 'Akses ke incident di luar lingkup ditolak.',
          code: 'incidents/scope-forbidden',
        ),
      );
    }
    return Right<Failure, Incident>(i);
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  @override
  Future<Either<Failure, Incident>> createIncident({
    required IncidentScope scope,
    required AuthSession session,
    required IncidentDraft draft,
  }) async {
    final guard = _scopeGuard(scope);
    if (guard != null) return Left<Failure, Incident>(guard);
    if (!scope.canCreate) {
      return Left<Failure, Incident>(
        const IncidentScopeForbiddenFailure(
          message: 'Peran ini tidak diizinkan membuat laporan insiden.',
          code: 'incidents/cannot-create',
        ),
      );
    }
    final errors = draft.errors;
    if (errors.isNotEmpty) {
      return Left<Failure, Incident>(
        IncidentValidationFailure(
          message: errors.values.first,
          code: 'incidents/validation',
        ),
      );
    }
    await _delay();

    final now = _clock();
    final id = 'incident_${now.microsecondsSinceEpoch}';
    final reportedEvent = IncidentEvent(
      id: '${id}_evt_1',
      incidentId: id,
      kind: IncidentEventKind.reported,
      actorId: session.user.id,
      actorDisplayName: session.user.displayName,
      actorRoleLabel: session.role.displayName,
      occurredAt: now,
      toStatus: IncidentStatus.pending,
      note: draft.description,
    );
    final incident = Incident(
      id: id,
      orgPath: scope.orgPath,
      category: draft.category!,
      severity: draft.severity,
      status: IncidentStatus.pending,
      title: draft.title.trim(),
      description: draft.description.trim(),
      reporterId: session.user.id,
      reporterDisplayName: session.user.displayName,
      reporterRoleLabel: session.role.displayName,
      reportedAt: now,
      lastTransitionAt: now,
      sppgId: scope.sppgId,
      schoolId: scope.schoolId ?? draft.schoolId,
      beneficiaryId: scope.beneficiaryId,
      batchId: draft.batchId,
      distributionId: draft.distributionId,
      menuId: draft.menuId,
      occurredAt: draft.occurredAt ?? now,
      affectedPortions: draft.affectedPortions,
      photos: List<IncidentPhoto>.unmodifiable(draft.photos),
      timeline: <IncidentEvent>[reportedEvent],
    );
    _incidents[id] = incident;
    _emitListSnapshot();
    _emitDetail(incident);
    return Right<Failure, Incident>(incident);
  }

  @override
  Future<Either<Failure, Incident>> transitionStatus({
    required IncidentScope scope,
    required AuthSession session,
    required String incidentId,
    required IncidentStatus next,
    String? note,
  }) async {
    final guard = _scopeGuard(scope);
    if (guard != null) return Left<Failure, Incident>(guard);
    if (!scope.canTriage) {
      return Left<Failure, Incident>(
        const IncidentScopeForbiddenFailure(
          message: 'Peran ini tidak diizinkan mengubah status laporan.',
          code: 'incidents/cannot-triage',
        ),
      );
    }
    final current = _incidents[incidentId];
    if (current == null) {
      return Left<Failure, Incident>(
        IncidentNotFoundFailure(
          message: 'Incident $incidentId tidak ditemukan',
          code: 'incidents/not-found',
        ),
      );
    }
    final guardTransition = assertCanTransition(current.status, next);
    if (guardTransition.isLeft()) {
      return guardTransition.fold(
        (Failure f) => Left<Failure, Incident>(f),
        (_) => throw StateError('unreachable'),
      );
    }

    await _delay();

    final now = _clock();
    final kind = _eventKindFor(next);
    final evt = IncidentEvent(
      id: '${incidentId}_evt_${current.timeline.length + 1}',
      incidentId: incidentId,
      kind: kind,
      actorId: session.user.id,
      actorDisplayName: session.user.displayName,
      actorRoleLabel: session.role.displayName,
      occurredAt: now,
      fromStatus: current.status,
      toStatus: next,
      note: note,
    );
    final updated = _withTimelinePrepended(
      current.copyWith(
        status: next,
        lastTransitionAt: now,
        assigneeId: scope.canTriage ? session.user.id : current.assigneeId,
        assigneeDisplayName: scope.canTriage
            ? session.user.displayName
            : current.assigneeDisplayName,
      ),
      evt,
    );
    _incidents[incidentId] = updated;
    _emitListSnapshot();
    _emitDetail(updated);
    return Right<Failure, Incident>(updated);
  }

  @override
  Future<Either<Failure, Incident>> addComment({
    required IncidentScope scope,
    required AuthSession session,
    required String incidentId,
    required String note,
  }) async {
    final guard = _scopeGuard(scope);
    if (guard != null) return Left<Failure, Incident>(guard);
    if (note.trim().isEmpty) {
      return Left<Failure, Incident>(
        const IncidentValidationFailure(
          message: 'Komentar tidak boleh kosong.',
          code: 'incidents/empty-comment',
        ),
      );
    }
    final current = _incidents[incidentId];
    if (current == null) {
      return Left<Failure, Incident>(
        IncidentNotFoundFailure(
          message: 'Incident $incidentId tidak ditemukan',
          code: 'incidents/not-found',
        ),
      );
    }
    if (!_visibleToScope(current, scope)) {
      return Left<Failure, Incident>(
        const IncidentScopeForbiddenFailure(
          message: 'Akses ke incident di luar lingkup ditolak.',
          code: 'incidents/scope-forbidden',
        ),
      );
    }

    await _delay();

    final now = _clock();
    final evt = IncidentEvent(
      id: '${incidentId}_evt_${current.timeline.length + 1}',
      incidentId: incidentId,
      kind: IncidentEventKind.commented,
      actorId: session.user.id,
      actorDisplayName: session.user.displayName,
      actorRoleLabel: session.role.displayName,
      occurredAt: now,
      note: note.trim(),
    );
    final updated = _withTimelinePrepended(
      current.copyWith(commentCount: current.commentCount + 1),
      evt,
    );
    _incidents[incidentId] = updated;
    _emitListSnapshot();
    _emitDetail(updated);
    return Right<Failure, Incident>(updated);
  }

  @override
  Future<Either<Failure, IncidentPhoto>> uploadPhoto({
    required IncidentScope scope,
    required AuthSession session,
    required String incidentId,
    required List<int> photoBytes,
    String? mimeType,
  }) async {
    final guard = _scopeGuard(scope);
    if (guard != null) return Left<Failure, IncidentPhoto>(guard);
    if (photoBytes.isEmpty) {
      return Left<Failure, IncidentPhoto>(
        const IncidentPhotoUploadFailure(
          message: 'Foto kosong.',
          code: 'incidents/empty-photo',
        ),
      );
    }
    final current = _incidents[incidentId];
    if (current == null) {
      return Left<Failure, IncidentPhoto>(
        IncidentNotFoundFailure(
          message: 'Incident $incidentId tidak ditemukan',
          code: 'incidents/not-found',
        ),
      );
    }
    if (!_visibleToScope(current, scope)) {
      return Left<Failure, IncidentPhoto>(
        const IncidentScopeForbiddenFailure(
          message: 'Akses ke incident di luar lingkup ditolak.',
          code: 'incidents/scope-forbidden',
        ),
      );
    }

    await _delay();

    final now = _clock();
    final photoId = 'photo_${now.microsecondsSinceEpoch}';
    final photo = IncidentPhoto(
      id: photoId,
      storagePath:
          'mock://${scope.orgPath}/incidents/$incidentId/$photoId.jpg',
      uploadedAt: now,
      bytes: List<int>.unmodifiable(photoBytes),
    );
    final updated = current.copyWith(
      photos: <IncidentPhoto>[...current.photos, photo],
    );
    _incidents[incidentId] = updated;
    _emitListSnapshot();
    _emitDetail(updated);
    return Right<Failure, IncidentPhoto>(photo);
  }

  /// Releases broadcast controllers. Wired to ref.onDispose in the
  /// providers file.
  Future<void> dispose() async {
    await _listCtl.close();
    for (final StreamController<Incident> c in _detailCtls.values) {
      await c.close();
    }
    _detailCtls.clear();
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  Failure? _scopeGuard(IncidentScope scope) {
    if (_forbiddenRoles.contains(scope.role)) {
      return IncidentScopeForbiddenFailure(
        message: 'Role ${scope.role.name} dilarang oleh kebijakan saat ini.',
        code: 'incidents/scope-forbidden',
      );
    }
    return null;
  }

  Future<void> _delay() async {
    if (_simulatedLatency > Duration.zero) {
      await Future<void>.delayed(_simulatedLatency);
    }
  }

  bool _visibleToScope(Incident incident, IncidentScope scope) {
    return incident.orgPath.startsWith(scope.orgPath);
  }

  List<Incident> _filtered(IncidentScope scope, IncidentListFilter filter) {
    final query = (filter.searchQuery ?? '').trim().toLowerCase();
    return _incidents.values
        .where(_visibleToScopeFilter(scope))
        .where((Incident i) {
          if (filter.statuses.isNotEmpty &&
              !filter.statuses.contains(i.status)) {
            return false;
          }
          if (filter.categories.isNotEmpty &&
              !filter.categories.contains(i.category)) {
            return false;
          }
          if (filter.severities.isNotEmpty &&
              !filter.severities.contains(i.severity)) {
            return false;
          }
          if (filter.assigneeId != null && i.assigneeId != filter.assigneeId) {
            return false;
          }
          if (filter.reporterId != null && i.reporterId != filter.reporterId) {
            return false;
          }
          if (filter.from != null && i.reportedAt.isBefore(filter.from!)) {
            return false;
          }
          if (filter.to != null && i.reportedAt.isAfter(filter.to!)) {
            return false;
          }
          if (query.isNotEmpty) {
            final hay =
                '${i.title}\n${i.description}'.toLowerCase();
            if (!hay.contains(query)) return false;
          }
          return true;
        })
        .toList()
      ..sort((Incident a, Incident b) =>
          b.reportedAt.compareTo(a.reportedAt));
  }

  bool Function(Incident) _visibleToScopeFilter(IncidentScope scope) {
    return (Incident i) => _visibleToScope(i, scope);
  }

  void _emitListSnapshot() {
    if (_listCtl.isClosed) return;
    _listCtl.add(_incidents.values.toList());
  }

  void _emitDetail(Incident incident) {
    final ctl = _detailCtls[incident.id];
    if (ctl != null && !ctl.isClosed) {
      ctl.add(incident);
    }
  }

  Incident _withTimelinePrepended(Incident incident, IncidentEvent evt) {
    return incident.copyWith(
      timeline: <IncidentEvent>[evt, ...incident.timeline],
    );
  }

  IncidentEventKind _eventKindFor(IncidentStatus status) {
    switch (status) {
      case IncidentStatus.verified:
        return IncidentEventKind.verified;
      case IncidentStatus.resolved:
        return IncidentEventKind.resolved;
      case IncidentStatus.rejected:
        return IncidentEventKind.rejected;
      case IncidentStatus.pending:
        return IncidentEventKind.commented;
    }
  }
}

// Extension that gives [Incident] a copyWith without touching the entity
// (kept here so the domain stays minimal). Phase 7 can promote this into
// the domain layer once incident_repository_impl.dart is ready.
extension IncidentCopyWith on Incident {
  Incident copyWith({
    IncidentStatus? status,
    DateTime? lastTransitionAt,
    String? assigneeId,
    String? assigneeDisplayName,
    int? commentCount,
    List<IncidentEvent>? timeline,
    List<IncidentPhoto>? photos,
  }) {
    return Incident(
      id: id,
      orgPath: orgPath,
      category: category,
      severity: severity,
      status: status ?? this.status,
      title: title,
      description: description,
      reporterId: reporterId,
      reporterDisplayName: reporterDisplayName,
      reporterRoleLabel: reporterRoleLabel,
      reportedAt: reportedAt,
      lastTransitionAt: lastTransitionAt ?? this.lastTransitionAt,
      sppgId: sppgId,
      schoolId: schoolId,
      beneficiaryId: beneficiaryId,
      batchId: batchId,
      distributionId: distributionId,
      menuId: menuId,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeDisplayName: assigneeDisplayName ?? this.assigneeDisplayName,
      occurredAt: occurredAt,
      affectedPortions: affectedPortions,
      photos: photos ?? this.photos,
      timeline: timeline ?? this.timeline,
      commentCount: commentCount ?? this.commentCount,
    );
  }
}
