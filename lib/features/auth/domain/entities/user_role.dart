// MBGTrack — UserRole entity.
//
// Canonical enum of operational roles defined in plans/architecture.md §2.
// Mirrored on the backend as the `role` custom claim and inside Firestore
// `roleAssignments.role`. Keep the wire format (snake_case strings) stable;
// adding a new role is additive — never reorder or rename existing values
// without a migration.

enum UserRole {
  superAdmin('super_admin'),
  regionalAdmin('regional_admin'),
  sppgManager('sppg_manager'),
  nutritionist('nutritionist'),
  kitchenStaff('kitchen_staff'),
  logistics('logistics'),
  schoolCoordinator('school_coordinator'),
  parent('parent'),
  auditor('auditor'),
  vendor('vendor');

  const UserRole(this.wire);

  /// Stable wire identifier persisted in Firestore + Auth claims.
  final String wire;

  /// Parse a wire identifier. Returns `null` on unknown values so callers
  /// can decide whether to fail open or closed.
  static UserRole? fromWire(String? wire) {
    if (wire == null || wire.isEmpty) return null;
    for (final role in UserRole.values) {
      if (role.wire == wire) return role;
    }
    return null;
  }

  /// Human-readable display name. Localized strings live in ARB files; this
  /// fallback is used in logs, debug surfaces, and tests.
  String get displayName => switch (this) {
        UserRole.superAdmin => 'Super Admin',
        UserRole.regionalAdmin => 'Regional Admin',
        UserRole.sppgManager => 'SPPG Manager',
        UserRole.nutritionist => 'Nutritionist',
        UserRole.kitchenStaff => 'Kitchen Staff',
        UserRole.logistics => 'Logistics',
        UserRole.schoolCoordinator => 'School Coordinator',
        UserRole.parent => 'Parent',
        UserRole.auditor => 'Auditor',
        UserRole.vendor => 'Vendor',
      };

  /// Whether this role requires an `orgPath` scope (architecture §8.2).
  /// Super admins and auditors are scoped to the national tree (`/ID`) but
  /// every other role needs a concrete subtree binding.
  bool get requiresOrgScope => switch (this) {
        UserRole.superAdmin => false,
        UserRole.auditor => false,
        _ => true,
      };

  /// Indicates whether the role is read-only (auditors per §2 row 9).
  bool get isReadOnly => this == UserRole.auditor;
}
