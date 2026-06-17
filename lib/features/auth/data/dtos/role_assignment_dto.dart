// MBGTrack — RoleAssignment DTO.
//
// Wire model for `roleAssignments/{id}` (architecture §7.3).

class RoleAssignmentDto {
  const RoleAssignmentDto({
    required this.id,
    required this.userId,
    required this.roleWire,
    required this.orgUnitId,
    required this.orgPath,
    required this.validFromMillis,
    this.validToMillis,
    this.grantedBy,
  });

  final String id;
  final String userId;

  /// `roleAssignments/{id}.role`, e.g. `super_admin`, `sppg_manager`.
  final String roleWire;

  final String orgUnitId;
  final String orgPath;
  final int validFromMillis;
  final int? validToMillis;
  final String? grantedBy;

  factory RoleAssignmentDto.fromMap(String id, Map<String, Object?> map) {
    final from = _readMillis(map['validFrom']);
    if (from == null) {
      throw FormatException(
        'roleAssignments/$id is missing validFrom (required).',
      );
    }
    return RoleAssignmentDto(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      roleWire: (map['role'] as String?) ?? '',
      orgUnitId: (map['orgUnitId'] as String?) ?? '',
      orgPath: (map['orgPath'] as String?) ?? '',
      validFromMillis: from,
      validToMillis: _readMillis(map['validTo']),
      grantedBy: map['grantedBy'] as String?,
    );
  }

  static int? _readMillis(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is DateTime) return value.millisecondsSinceEpoch;
    return null;
  }
}
