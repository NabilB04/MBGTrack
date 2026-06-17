// MBGTrack — Incident remote datasource (Firestore).
//
// Wraps cloud_firestore reads / writes so the repository stays free of
// SDK imports and so the local cache + fake-firestore tests can swap in
// a stub. Phase 6 ships the surface; the live binding lands in Phase 7
// alongside the outbox queue.
//
// Collection layout (architecture §7.2):
//   incidents/{id}                       — root incident doc
//   incidents/{id}/timeline/{eventId}    — append-only event log
//                                          (mirrored into the parent
//                                          doc's `timeline[]` cache for
//                                          fast reads)
//   incidents/{id}/photos/{photoId}      — pointer docs to Cloud Storage
//                                          paths

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:mbgtrack/features/incidents/data/dtos/incident_dto.dart';
import 'package:mbgtrack/features/incidents/data/dtos/incident_event_dto.dart';
import 'package:mbgtrack/features/incidents/data/dtos/incident_photo_dto.dart';

const String incidentsCollection = 'incidents';

class IncidentRemoteDatasource {
  IncidentRemoteDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _root =>
      _firestore.collection(incidentsCollection);

  /// Streams every incident inside [orgPath] sorted `reportedAt` desc.
  /// Phase 6's filter object is honored client-side in the repository
  /// (mock); the production datasource also pushes the discriminating
  /// fields onto the `where(...)` chain to keep payload small.
  Stream<List<IncidentDto>> watchList({
    required String orgPath,
    String? sppgId,
    String? schoolId,
    Set<String> statuses = const <String>{},
    Set<String> categories = const <String>{},
  }) {
    var query = _root
        .where('orgPath', isGreaterThanOrEqualTo: orgPath)
        .where('orgPath', isLessThan: '$orgPath~')
        .orderBy('orgPath')
        .orderBy('reportedAt', descending: true);
    if (sppgId != null) {
      query = query.where('sppgId', isEqualTo: sppgId);
    }
    if (schoolId != null) {
      query = query.where('schoolId', isEqualTo: schoolId);
    }
    if (statuses.isNotEmpty) {
      query = query.where('status', whereIn: statuses.toList());
    }
    if (categories.isNotEmpty) {
      query = query.where('category', whereIn: categories.toList());
    }
    return query.snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snap) =>
              snap.docs.map(_dtoFromDoc).toList(growable: false),
        );
  }

  Future<List<IncidentDto>> loadList({
    required String orgPath,
    String? sppgId,
    String? schoolId,
    Set<String> statuses = const <String>{},
    Set<String> categories = const <String>{},
    Source source = Source.serverAndCache,
  }) async {
    var query = _root
        .where('orgPath', isGreaterThanOrEqualTo: orgPath)
        .where('orgPath', isLessThan: '$orgPath~')
        .orderBy('orgPath')
        .orderBy('reportedAt', descending: true);
    if (sppgId != null) {
      query = query.where('sppgId', isEqualTo: sppgId);
    }
    if (schoolId != null) {
      query = query.where('schoolId', isEqualTo: schoolId);
    }
    if (statuses.isNotEmpty) {
      query = query.where('status', whereIn: statuses.toList());
    }
    if (categories.isNotEmpty) {
      query = query.where('category', whereIn: categories.toList());
    }
    final snap = await query.get(GetOptions(source: source));
    return snap.docs.map(_dtoFromDoc).toList(growable: false);
  }

  Stream<IncidentDto?> watchById(String id) {
    return _root.doc(id).snapshots().map(
      (DocumentSnapshot<Map<String, dynamic>> doc) {
        if (!doc.exists) return null;
        return _dtoFromDoc(doc);
      },
    );
  }

  Future<IncidentDto?> loadById(String id) async {
    final doc = await _root.doc(id).get();
    if (!doc.exists) return null;
    return _dtoFromDoc(doc);
  }

  /// Idempotent create: writes the incident doc + appends the seed
  /// `reported` event in a single batched transaction. Phase 7 wires
  /// this through a Cloud Function gateway so the audit emission stays
  /// authoritative (architecture §8.3 "writes route through Functions").
  Future<void> createIncident({
    required IncidentDto incident,
    required IncidentEventDto reportedEvent,
  }) async {
    final batch = _firestore.batch();
    batch.set(_root.doc(incident.id), incident.toJson());
    batch.set(
      _root.doc(incident.id).collection('timeline').doc(reportedEvent.id),
      reportedEvent.toJson(),
    );
    await batch.commit();
  }

  Future<void> appendEvent({
    required String incidentId,
    required IncidentEventDto event,
    required Map<String, dynamic> incidentPatch,
  }) async {
    final batch = _firestore.batch();
    batch.set(
      _root.doc(incidentId).collection('timeline').doc(event.id),
      event.toJson(),
    );
    batch.update(_root.doc(incidentId), incidentPatch);
    await batch.commit();
  }

  Future<void> attachPhoto({
    required String incidentId,
    required IncidentPhotoDto photo,
  }) async {
    await _root
        .doc(incidentId)
        .collection('photos')
        .doc(photo.id)
        .set(photo.toJson());
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  IncidentDto _dtoFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final json = <String, dynamic>{
      ...data,
      'id': doc.id,
      if (data['reportedAt'] is Timestamp)
        'reportedAt': (data['reportedAt'] as Timestamp).millisecondsSinceEpoch,
      if (data['lastTransitionAt'] is Timestamp)
        'lastTransitionAt':
            (data['lastTransitionAt'] as Timestamp).millisecondsSinceEpoch,
      if (data['occurredAt'] is Timestamp)
        'occurredAt': (data['occurredAt'] as Timestamp).millisecondsSinceEpoch,
    };
    return IncidentDto.fromJson(json);
  }
}
