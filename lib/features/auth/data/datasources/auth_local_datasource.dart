// MBGTrack — Auth local cache.
//
// Persists a tiny shadow of the active session so the splash page can
// render straight into the role's home tab on warm start (architecture
// §6.1, §10.3 optimistic UI). Only non-secret hints land here; the
// Firebase Auth ID token + refresh token live in the SDK's secure store
// already.

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthCacheSnapshot {
  const AuthCacheSnapshot({
    required this.userId,
    required this.activeAssignmentId,
    required this.activeRoleWire,
    required this.activeOrgPath,
    required this.cachedAtMillis,
    this.deviceId,
  });

  final String userId;
  final String activeAssignmentId;
  final String activeRoleWire;
  final String activeOrgPath;
  final int cachedAtMillis;
  final String? deviceId;

  Map<String, Object?> toJson() => <String, Object?>{
        'userId': userId,
        'activeAssignmentId': activeAssignmentId,
        'activeRoleWire': activeRoleWire,
        'activeOrgPath': activeOrgPath,
        'cachedAtMillis': cachedAtMillis,
        'deviceId': deviceId,
      };

  factory AuthCacheSnapshot.fromJson(Map<String, Object?> json) {
    return AuthCacheSnapshot(
      userId: (json['userId'] as String?) ?? '',
      activeAssignmentId: (json['activeAssignmentId'] as String?) ?? '',
      activeRoleWire: (json['activeRoleWire'] as String?) ?? '',
      activeOrgPath: (json['activeOrgPath'] as String?) ?? '',
      cachedAtMillis: (json['cachedAtMillis'] as int?) ?? 0,
      deviceId: json['deviceId'] as String?,
    );
  }
}

abstract interface class AuthLocalDataSource {
  Future<AuthCacheSnapshot?> read();
  Future<void> write(AuthCacheSnapshot snapshot);
  Future<void> clear();
}

class SecureAuthLocalDataSource implements AuthLocalDataSource {
  SecureAuthLocalDataSource(this._storage);

  static const String _kKey = 'mbg.auth.session.snapshot';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthCacheSnapshot?> read() async {
    final raw = await _storage.read(key: _kKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      return AuthCacheSnapshot.fromJson(json);
    } catch (_) {
      // Corrupt cache — drop it. A fresh session will repopulate.
      await _storage.delete(key: _kKey);
      return null;
    }
  }

  @override
  Future<void> write(AuthCacheSnapshot snapshot) {
    return _storage.write(key: _kKey, value: jsonEncode(snapshot.toJson()));
  }

  @override
  Future<void> clear() => _storage.delete(key: _kKey);
}
