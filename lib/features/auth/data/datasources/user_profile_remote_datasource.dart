// MBGTrack — User profile remote datasource.
//
// Reads `users/{uid}` and `roleAssignments` (filtered to userId) from
// Firestore. Returns DTOs only — the repository runs the mappers.

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:mbgtrack/core/error/app_exception.dart';
import 'package:mbgtrack/features/auth/data/dtos/role_assignment_dto.dart';
import 'package:mbgtrack/features/auth/data/dtos/user_profile_dto.dart';

class UserProfileRemoteDataSource {
  UserProfileRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<UserProfileDto?> readProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      final data = _normalize(doc.data() ?? const <String, Object?>{});
      return UserProfileDto.fromMap(uid, data);
    } on FirebaseException catch (e, st) {
      throw _mapFirebase(e, st);
    }
  }

  Future<List<RoleAssignmentDto>> readAssignments(String uid) async {
    try {
      final query = await _firestore
          .collection('roleAssignments')
          .where('userId', isEqualTo: uid)
          .get();
      return query.docs
          .map(
            (doc) => RoleAssignmentDto.fromMap(
              doc.id,
              _normalize(doc.data()),
            ),
          )
          .toList(growable: false);
    } on FirebaseException catch (e, st) {
      throw _mapFirebase(e, st);
    }
  }

  /// Firestore returns Timestamp objects for server-side timestamps; the
  /// DTOs expect epoch milliseconds. This converter walks the top-level map
  /// and rewrites Timestamps in-place. Nested maps are not expected for the
  /// auth collections; if introduced, extend this helper.
  Map<String, Object?> _normalize(Map<String, Object?> raw) {
    final out = <String, Object?>{};
    raw.forEach((key, value) {
      if (value is Timestamp) {
        out[key] = value.millisecondsSinceEpoch;
      } else {
        out[key] = value;
      }
    });
    return out;
  }

  AppException _mapFirebase(FirebaseException e, StackTrace stackTrace) {
    final kind = switch (e.code) {
      'permission-denied' => AppExceptionKind.permission,
      'unavailable' || 'deadline-exceeded' => AppExceptionKind.network,
      'cancelled' => AppExceptionKind.cancelled,
      _ => AppExceptionKind.server,
    };
    return AppException(
      kind: kind,
      code: e.code,
      message: e.message,
      cause: e,
      stackTrace: stackTrace,
    );
  }
}
