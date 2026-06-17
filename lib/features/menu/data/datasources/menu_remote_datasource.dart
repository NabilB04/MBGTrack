// MBGTrack — Menu remote datasource (Firestore).
//
// Wraps `cloud_firestore` calls so the repository stays free of SDK
// imports and so the local cache / fake-firestore tests can swap in a
// stub. Phase 4 ships the surface but only the read paths are exercised
// — write paths (drafts, approvals) land in Phase 4.5+.
//
// Collection layout (mirrors architecture §7.2):
//   menuPlans/{planId}              — one doc per `dateOps` per SPPG.
//                                     Doc id encodes both for stable
//                                     idempotency: `{sppgId}_{dateOps}`.
//   menuPlans/{planId}/items/{itemId}
//                                     — flattened into MenuDto.meals at
//                                     read time by the datasource.
//
// Indexing (architecture §7.4):
//   composite (orgPath, dateOps, status) — used here for period reads.

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:mbgtrack/features/menu/data/dtos/menu_dto.dart';

/// Top-level Firestore collection name. Centralized so Phase 5 can
/// evolve it without hunting through call sites.
const String menuPlansCollection = 'menuPlans';

class MenuRemoteDatasource {
  MenuRemoteDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  /// Streams every menu in [orgPath] with `dateOps` in
  /// [`startDateOps`, `endDateOps`]. Server-enforced security rules also
  /// gate the query, but we still pass `orgPath` as a `>=`/`<=` prefix
  /// pair so the materialized-path filter from architecture §8.3 is
  /// expressed client-side too.
  Stream<List<MenuDto>> watchPlan({
    required String orgPath,
    required String startDateOps,
    required String endDateOps,
    String? sppgId,
  }) {
    var query = _firestore
        .collection(menuPlansCollection)
        .where('orgPath', isGreaterThanOrEqualTo: orgPath)
        .where('orgPath', isLessThan: '$orgPath~')
        .where('dateOps', isGreaterThanOrEqualTo: startDateOps)
        .where('dateOps', isLessThanOrEqualTo: endDateOps)
        .orderBy('orgPath')
        .orderBy('dateOps');
    if (sppgId != null) {
      query = query.where('sppgId', isEqualTo: sppgId);
    }
    return query.snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snap) =>
              snap.docs.map(_dtoFromDoc).toList(growable: false),
        );
  }

  /// One-shot read for the same query.
  Future<List<MenuDto>> loadPlan({
    required String orgPath,
    required String startDateOps,
    required String endDateOps,
    String? sppgId,
    Source source = Source.serverAndCache,
  }) async {
    var query = _firestore
        .collection(menuPlansCollection)
        .where('orgPath', isGreaterThanOrEqualTo: orgPath)
        .where('orgPath', isLessThan: '$orgPath~')
        .where('dateOps', isGreaterThanOrEqualTo: startDateOps)
        .where('dateOps', isLessThanOrEqualTo: endDateOps)
        .orderBy('orgPath')
        .orderBy('dateOps');
    if (sppgId != null) {
      query = query.where('sppgId', isEqualTo: sppgId);
    }
    final snap = await query.get(GetOptions(source: source));
    return snap.docs.map(_dtoFromDoc).toList(growable: false);
  }

  /// Single-doc fetch by `menuPlans/{menuId}`.
  Future<MenuDto?> loadMenu(String menuId) async {
    final snap = await _firestore
        .collection(menuPlansCollection)
        .doc(menuId)
        .get();
    if (!snap.exists) return null;
    return _dtoFromDoc(snap);
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  MenuDto _dtoFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final json = <String, dynamic>{
      ...data,
      'id': doc.id,
      // Firestore Timestamps -> epoch ms for the wire-only DTO.
      if (data['createdAt'] is Timestamp)
        'createdAt': (data['createdAt'] as Timestamp).millisecondsSinceEpoch,
      if (data['updatedAt'] is Timestamp)
        'updatedAt': (data['updatedAt'] as Timestamp).millisecondsSinceEpoch,
    };
    return MenuDto.fromJson(json);
  }
}
