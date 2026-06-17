// MBGTrack — DashboardScope.
//
// What slice of the world a dashboard query covers. Built from the active
// AuthSession by the controller and threaded into the repository so the
// mock layer (and later the Firestore implementation) can pick the right
// pre-aggregated `/aggregates/...` document — see architecture §7.6 and
// §13.2 client-tier guidance ("never compute KPIs over raw collections").

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';

enum DashboardScopeKind {
  /// Whole country — Super Admin landing.
  national,

  /// A province / kabupaten subtree — Regional Admin.
  region,

  /// A single SPPG — SPPG Manager, Nutritionist, Kitchen Staff, Logistics.
  sppg,

  /// A single school — School Coordinator.
  school,

  /// A single beneficiary (child) — Parent.
  beneficiary,

  /// Read-only national/regional view — Auditor.
  audit,
}

class DashboardScope extends Equatable {
  const DashboardScope({
    required this.kind,
    required this.role,
    required this.orgPath,
    this.orgUnitId,
    this.beneficiaryId,
  });

  final DashboardScopeKind kind;
  final UserRole role;

  /// Materialized org path (e.g. `/ID/JB/BDG/SPPG-001`) that bounds every
  /// aggregate read.
  final String orgPath;

  /// `orgUnits/{id}` doc the scope resolves to.
  final String? orgUnitId;

  /// Only set when [kind] is [DashboardScopeKind.beneficiary].
  final String? beneficiaryId;

  @override
  List<Object?> get props =>
      <Object?>[kind, role, orgPath, orgUnitId, beneficiaryId];
}
