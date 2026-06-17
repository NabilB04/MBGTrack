// MBGTrack — Incident fixtures.
//
// Phase 6 ships without `incidents/` reads. The mock repository seeds
// from this catalog so the list / detail / timeline screens render
// realistic data per role/scope before any backend wiring exists.
//
// Numbers + copy were tuned to architecture §1 (national scale, ~80M
// beneficiaries) and §6.10 (anomaly center) so reviewers see incidents
// at the right magnitude.

import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_category.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_event.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';

List<Incident> buildMockIncidents({
  required DateTime now,
  String orgPath = '/ID/JB/BDG/SPPG-001',
  String sppgId = 'org-sppg-001',
}) {
  return <Incident>[
    _lateDelivery(now: now, orgPath: orgPath, sppgId: sppgId),
    _missingMeals(now: now, orgPath: orgPath, sppgId: sppgId),
    _foodQualityResolved(now: now, orgPath: orgPath, sppgId: sppgId),
    _hygieneCritical(now: now, orgPath: orgPath, sppgId: sppgId),
    _damagedPackagingRejected(now: now, orgPath: orgPath, sppgId: sppgId),
  ];
}

Incident _lateDelivery({
  required DateTime now,
  required String orgPath,
  required String sppgId,
}) {
  final reportedAt = now.subtract(const Duration(hours: 2, minutes: 14));
  return Incident(
    id: 'incident_mock_001',
    orgPath: orgPath,
    sppgId: sppgId,
    schoolId: 'school-201',
    distributionId: 'distribution-mock-1',
    category: IncidentCategory.lateDelivery,
    severity: IncidentSeverity.major,
    status: IncidentStatus.pending,
    title: 'Pengiriman tiba 90 menit terlambat',
    description:
        'Truk dari SPPG-001 mengalami keterlambatan akibat kemacetan. '
        'Tiba di SDN 12 Bandung pukul 13:10, di luar SLA antar < 12:00.',
    reporterId: 'user-school-001',
    reporterDisplayName: 'Ibu Sari Wahyuni',
    reporterRoleLabel: 'Koordinator Sekolah',
    reportedAt: reportedAt,
    lastTransitionAt: reportedAt,
    occurredAt: reportedAt.subtract(const Duration(minutes: 25)),
    affectedPortions: 412,
    timeline: <IncidentEvent>[
      IncidentEvent(
        id: 'evt_001_1',
        incidentId: 'incident_mock_001',
        kind: IncidentEventKind.reported,
        actorId: 'user-school-001',
        actorDisplayName: 'Ibu Sari Wahyuni',
        actorRoleLabel: 'Koordinator Sekolah',
        occurredAt: reportedAt,
        toStatus: IncidentStatus.pending,
        note: 'Awal laporan keterlambatan distribusi.',
      ),
    ],
  );
}

Incident _missingMeals({
  required DateTime now,
  required String orgPath,
  required String sppgId,
}) {
  final reportedAt = now.subtract(const Duration(hours: 6, minutes: 30));
  final verifiedAt = now.subtract(const Duration(hours: 1));
  return Incident(
    id: 'incident_mock_002',
    orgPath: orgPath,
    sppgId: sppgId,
    schoolId: 'school-204',
    distributionId: 'distribution-mock-2',
    category: IncidentCategory.missingMeals,
    severity: IncidentSeverity.warning,
    status: IncidentStatus.verified,
    title: '3 porsi kurang dari manifest',
    description:
        'Manifest mencantumkan 415 porsi, namun hanya 412 yang diterima '
        'dan diverifikasi melalui hitung manual + foto.',
    reporterId: 'user-school-002',
    reporterDisplayName: 'Bapak Andi Pratama',
    reporterRoleLabel: 'Koordinator Sekolah',
    reportedAt: reportedAt,
    lastTransitionAt: verifiedAt,
    assigneeId: 'user-mgr-001',
    assigneeDisplayName: 'Bu Linda (Manajer SPPG)',
    occurredAt: reportedAt.subtract(const Duration(minutes: 45)),
    affectedPortions: 3,
    commentCount: 1,
    timeline: <IncidentEvent>[
      IncidentEvent(
        id: 'evt_002_2',
        incidentId: 'incident_mock_002',
        kind: IncidentEventKind.verified,
        actorId: 'user-mgr-001',
        actorDisplayName: 'Bu Linda',
        actorRoleLabel: 'Manajer SPPG',
        occurredAt: verifiedAt,
        fromStatus: IncidentStatus.pending,
        toStatus: IncidentStatus.verified,
        note: 'Cek-ulang manifest dan dokumentasi pengirim.',
      ),
      IncidentEvent(
        id: 'evt_002_1',
        incidentId: 'incident_mock_002',
        kind: IncidentEventKind.reported,
        actorId: 'user-school-002',
        actorDisplayName: 'Bapak Andi Pratama',
        actorRoleLabel: 'Koordinator Sekolah',
        occurredAt: reportedAt,
        toStatus: IncidentStatus.pending,
      ),
    ],
  );
}

Incident _foodQualityResolved({
  required DateTime now,
  required String orgPath,
  required String sppgId,
}) {
  final reportedAt = now.subtract(const Duration(days: 1, hours: 3));
  final verifiedAt = now.subtract(const Duration(days: 1, hours: 1));
  final resolvedAt = now.subtract(const Duration(hours: 18));
  return Incident(
    id: 'incident_mock_003',
    orgPath: orgPath,
    sppgId: sppgId,
    schoolId: 'school-203',
    menuId: 'menu_org-sppg-001_2026-06-07',
    category: IncidentCategory.foodQuality,
    severity: IncidentSeverity.warning,
    status: IncidentStatus.resolved,
    title: 'Tumis kangkung terlalu asin',
    description:
        '5 siswa mengeluh rasa tumis kangkung terlalu asin pada menu hari '
        'Senin. Tim juru masak mengoreksi takaran garam pada batch '
        'berikutnya.',
    reporterId: 'user-school-003',
    reporterDisplayName: 'Ibu Yuni',
    reporterRoleLabel: 'Koordinator Sekolah',
    reportedAt: reportedAt,
    lastTransitionAt: resolvedAt,
    assigneeId: 'user-nutritionist-001',
    assigneeDisplayName: 'Sdr. Rifqi (Ahli Gizi)',
    occurredAt: reportedAt.subtract(const Duration(hours: 2)),
    affectedPortions: 5,
    commentCount: 2,
    timeline: <IncidentEvent>[
      IncidentEvent(
        id: 'evt_003_3',
        incidentId: 'incident_mock_003',
        kind: IncidentEventKind.resolved,
        actorId: 'user-nutritionist-001',
        actorDisplayName: 'Sdr. Rifqi',
        actorRoleLabel: 'Ahli Gizi',
        occurredAt: resolvedAt,
        fromStatus: IncidentStatus.verified,
        toStatus: IncidentStatus.resolved,
        note: 'Resep diperbarui, batch berikut sudah pas asinnya.',
      ),
      IncidentEvent(
        id: 'evt_003_2',
        incidentId: 'incident_mock_003',
        kind: IncidentEventKind.verified,
        actorId: 'user-mgr-001',
        actorDisplayName: 'Bu Linda',
        actorRoleLabel: 'Manajer SPPG',
        occurredAt: verifiedAt,
        fromStatus: IncidentStatus.pending,
        toStatus: IncidentStatus.verified,
      ),
      IncidentEvent(
        id: 'evt_003_1',
        incidentId: 'incident_mock_003',
        kind: IncidentEventKind.reported,
        actorId: 'user-school-003',
        actorDisplayName: 'Ibu Yuni',
        actorRoleLabel: 'Koordinator Sekolah',
        occurredAt: reportedAt,
        toStatus: IncidentStatus.pending,
      ),
    ],
  );
}

Incident _hygieneCritical({
  required DateTime now,
  required String orgPath,
  required String sppgId,
}) {
  final reportedAt = now.subtract(const Duration(hours: 11));
  return Incident(
    id: 'incident_mock_004',
    orgPath: orgPath,
    sppgId: sppgId,
    batchId: 'batch-mock-04',
    category: IncidentCategory.hygiene,
    severity: IncidentSeverity.critical,
    status: IncidentStatus.pending,
    title: 'Indikasi kontaminasi pada area pengemasan',
    description:
        'Auditor lapangan menemukan jejak kontaminasi pada permukaan area '
        'pengemasan. Memerlukan inspeksi mendalam dan pemberhentian batch.',
    reporterId: 'user-auditor-007',
    reporterDisplayName: 'Tim Audit Regional',
    reporterRoleLabel: 'Auditor',
    reportedAt: reportedAt,
    lastTransitionAt: reportedAt,
    occurredAt: reportedAt.subtract(const Duration(minutes: 30)),
    affectedPortions: 4148,
    timeline: <IncidentEvent>[
      IncidentEvent(
        id: 'evt_004_1',
        incidentId: 'incident_mock_004',
        kind: IncidentEventKind.reported,
        actorId: 'user-auditor-007',
        actorDisplayName: 'Tim Audit Regional',
        actorRoleLabel: 'Auditor',
        occurredAt: reportedAt,
        toStatus: IncidentStatus.pending,
        note: 'Eskalasi prioritas tertinggi.',
      ),
    ],
  );
}

Incident _damagedPackagingRejected({
  required DateTime now,
  required String orgPath,
  required String sppgId,
}) {
  final reportedAt = now.subtract(const Duration(days: 2, hours: 5));
  final rejectedAt = now.subtract(const Duration(days: 2));
  return Incident(
    id: 'incident_mock_005',
    orgPath: orgPath,
    sppgId: sppgId,
    distributionId: 'distribution-mock-5',
    category: IncidentCategory.damagedPackaging,
    severity: IncidentSeverity.info,
    status: IncidentStatus.rejected,
    title: 'Kemasan retak (palsu positif)',
    description:
        'Terdeteksi laporan kemasan retak. Setelah dicek ulang, retakan '
        'berasal dari proses unboxing oleh siswa, bukan kerusakan transit.',
    reporterId: 'user-parent-009',
    reporterDisplayName: 'Bapak Hari',
    reporterRoleLabel: 'Orang Tua',
    reportedAt: reportedAt,
    lastTransitionAt: rejectedAt,
    assigneeId: 'user-mgr-001',
    assigneeDisplayName: 'Bu Linda',
    timeline: <IncidentEvent>[
      IncidentEvent(
        id: 'evt_005_2',
        incidentId: 'incident_mock_005',
        kind: IncidentEventKind.rejected,
        actorId: 'user-mgr-001',
        actorDisplayName: 'Bu Linda',
        actorRoleLabel: 'Manajer SPPG',
        occurredAt: rejectedAt,
        fromStatus: IncidentStatus.pending,
        toStatus: IncidentStatus.rejected,
        note: 'Konfirmasi false positive setelah inspeksi langsung.',
      ),
      IncidentEvent(
        id: 'evt_005_1',
        incidentId: 'incident_mock_005',
        kind: IncidentEventKind.reported,
        actorId: 'user-parent-009',
        actorDisplayName: 'Bapak Hari',
        actorRoleLabel: 'Orang Tua',
        occurredAt: reportedAt,
        toStatus: IncidentStatus.pending,
      ),
    ],
  );
}
