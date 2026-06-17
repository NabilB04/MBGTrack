// MBGTrack — UserProfile DTO.
//
// Wire model for `users/{userId}` (architecture §7.3). DTOs live in the
// data layer and are mapped to domain entities (lib/features/auth/data/
// mappers/user_profile_mapper.dart). Keeping the JSON shape decoupled from
// the entity protects the domain from Firestore schema drift.

class UserProfileDto {
  const UserProfileDto({
    required this.id,
    required this.displayName,
    required this.statusWire,
    this.email,
    this.phone,
    this.locale,
    this.lastActiveAtMillis,
    this.defaultRoleAssignmentId,
  });

  final String id;
  final String displayName;
  final String? email;
  final String? phone;

  /// Wire-format value of users/{id}.status. Mapper converts to enum.
  /// Allowed: `active`, `pending_verification`, `suspended`, `disabled`.
  final String statusWire;

  /// BCP-47 locale tag.
  final String? locale;

  /// `users/{id}.lastActiveAt` serialized as epoch milliseconds. Firestore
  /// returns Timestamp; the remote datasource converts before constructing.
  final int? lastActiveAtMillis;

  /// Optional pointer into roleAssignments — the assignment the user last
  /// acted as. Used to pre-select an active role when a user has many.
  final String? defaultRoleAssignmentId;

  factory UserProfileDto.fromMap(String id, Map<String, Object?> map) {
    return UserProfileDto(
      id: id,
      displayName: (map['name'] as String?) ?? (map['displayName'] as String?) ?? '',
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      statusWire: (map['status'] as String?) ?? 'active',
      locale: map['locale'] as String?,
      lastActiveAtMillis: _readMillis(map['lastActiveAt']),
      defaultRoleAssignmentId: map['defaultRoleId'] as String?,
    );
  }

  /// Server-side timestamps arrive as objects with `.millisecondsSinceEpoch`
  /// (Firestore Timestamp). The remote datasource normalizes them through
  /// this helper before instantiation so the DTO stays free of Firebase
  /// types.
  static int? _readMillis(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is DateTime) return value.millisecondsSinceEpoch;
    return null;
  }
}
