// MBGTrack — Dashboard fixtures.
//
// Phase 3 ships without Firestore. The mock repository draws every
// projection from this file so demos and widget tests see realistic,
// deterministic data per scope/role. When Phase 5+ wires the live
// `/aggregates/...` reads, this file is deleted along with the mock repo.
//
// Numbers and copy were tuned to architecture §1 (national scale, 80M
// beneficiaries) and §2 (per-role lenses) so what reviewers see on the
// home screen matches the program's real magnitudes.

import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/active_incident.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/ai_insight.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/meals_distributed.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/nutrition_score.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/schools_monitored.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/today_status.dart';

/// Builds a `DashboardSummary` whose card slots reflect both the active
/// scope (national / regional / sppg / school / beneficiary) and the
/// caller's role (so a Parent's payload never carries admin-only KPIs).
DashboardSummary buildMockSummary({
  required DashboardScope scope,
  DateTime? now,
  int variant = 0,
}) {
  final stamp = now ?? DateTime.now();
  switch (scope.kind) {
    case DashboardScopeKind.national:
      return _nationalSummary(scope, stamp, variant);
    case DashboardScopeKind.region:
      return _regionalSummary(scope, stamp, variant);
    case DashboardScopeKind.sppg:
      return _sppgSummary(scope, stamp, variant);
    case DashboardScopeKind.school:
      return _schoolSummary(scope, stamp, variant);
    case DashboardScopeKind.beneficiary:
      return _beneficiarySummary(scope, stamp, variant);
    case DashboardScopeKind.audit:
      return _auditSummary(scope, stamp, variant);
  }
}

// ---------------------------------------------------------------------------
// National — Super Admin
// ---------------------------------------------------------------------------

DashboardSummary _nationalSummary(
  DashboardScope scope,
  DateTime stamp,
  int variant,
) {
  final jitter = variant * 12_500;
  return DashboardSummary(
    scope: scope,
    refreshedAt: stamp,
    todayStatus: TodayStatus(
      level: TodayStatusLevel.attention,
      headline: 'Distribusi nasional 92% sesuai rencana',
      dateOps: _dateOps(stamp),
      plannedMeals: 12_400_000,
      deliveredMeals: 11_408_000 + jitter,
      consumedMeals: 10_320_000 + jitter,
      activeBatches: 1_842,
      completedBatches: 21_736,
      lastUpdatedAt: stamp,
    ),
    mealsDistributed: MealsDistributed(
      today: 11_408_000 + jitter,
      weekToDate: 78_240_000,
      monthToDate: 318_900_000,
      yearToDate: 3_812_500_000,
      weeklyTrend: const <int>[
        10_980_000,
        11_120_000,
        11_410_000,
        11_320_000,
        11_640_000,
        11_280_000,
        11_408_000,
      ],
      deltaVsYesterdayPct: 1.1,
    ),
    schoolsMonitored: const SchoolsMonitored(
      totalSchools: 248_120,
      servedToday: 224_810,
      pendingToday: 19_230,
      blockedToday: 4_080,
      coveragePct: 90.6,
    ),
    nutritionScore: const NutritionScore(
      score: 86.4,
      grade: NutritionGrade.good,
      kcalAdequacyPct: 91.2,
      proteinAdequacyPct: 88.7,
      ironAdequacyPct: 78.5,
      calciumAdequacyPct: 81.4,
      vitaminAAdequacyPct: 84.9,
      sampledScans: 1_482_310,
      deltaVsLastWeekPct: 0.8,
    ),
    activeIncident: ActiveIncident(
      id: 'incident_nat_001',
      severity: IncidentSeverity.major,
      category: IncidentCategory.distributionDelay,
      title: 'Keterlambatan distribusi di 3 provinsi',
      description:
          'Cuaca buruk menahan armada di Sulawesi Tengah, NTT, dan Maluku '
          'Utara. SLA antar < 90 menit terlanggar pada 142 SPPG.',
      openCount: 27,
      openedAt: stamp.subtract(const Duration(hours: 2, minutes: 14)),
      scopeLabel: 'Indonesia',
      assigneeName: 'Tim Logistik Pusat',
    ),
    aiInsight: AiInsight(
      id: 'insight_nat_001',
      tone: InsightTone.positive,
      category: InsightCategory.nutrition,
      title: 'Skor gizi naik 0.8 poin minggu ini',
      body:
          'Peningkatan terutama dari adekuasi protein di Sumatera & Jawa. '
          'Pertimbangkan replikasi menu "Telur Balado + Tempe" ke regional '
          'dengan skor di bawah 80.',
      confidence: 0.82,
      modelVersion: 'mbg-insight-v0.4',
      generatedAt: stamp.subtract(const Duration(minutes: 38)),
      callToAction: 'Lihat menu rekomendasi',
      callToActionRoute: 'menus',
    ),
  );
}

// ---------------------------------------------------------------------------
// Regional — Regional Admin
// ---------------------------------------------------------------------------

DashboardSummary _regionalSummary(
  DashboardScope scope,
  DateTime stamp,
  int variant,
) {
  final jitter = variant * 1_200;
  return DashboardSummary(
    scope: scope,
    refreshedAt: stamp,
    todayStatus: TodayStatus(
      level: TodayStatusLevel.onTrack,
      headline: 'Distribusi sesuai jadwal di 142 SPPG',
      dateOps: _dateOps(stamp),
      plannedMeals: 612_400,
      deliveredMeals: 598_120 + jitter,
      consumedMeals: 561_780 + jitter,
      activeBatches: 96,
      completedBatches: 1_104,
      lastUpdatedAt: stamp,
    ),
    mealsDistributed: MealsDistributed(
      today: 598_120 + jitter,
      weekToDate: 4_018_500,
      monthToDate: 16_240_900,
      yearToDate: 192_350_000,
      weeklyTrend: const <int>[
        572_400,
        581_200,
        590_300,
        586_800,
        604_100,
        581_900,
        598_120,
      ],
      deltaVsYesterdayPct: 2.8,
    ),
    schoolsMonitored: const SchoolsMonitored(
      totalSchools: 12_480,
      servedToday: 11_920,
      pendingToday: 480,
      blockedToday: 80,
      coveragePct: 95.5,
    ),
    nutritionScore: const NutritionScore(
      score: 88.1,
      grade: NutritionGrade.good,
      kcalAdequacyPct: 92.5,
      proteinAdequacyPct: 90.2,
      ironAdequacyPct: 80.8,
      calciumAdequacyPct: 83.1,
      vitaminAAdequacyPct: 86.4,
      sampledScans: 78_450,
      deltaVsLastWeekPct: 1.4,
    ),
    activeIncident: ActiveIncident(
      id: 'incident_reg_001',
      severity: IncidentSeverity.warning,
      category: IncidentCategory.reconciliationMismatch,
      title: 'Selisih porsi terdeteksi di 4 SPPG',
      description:
          'Selisih > 3% antara jumlah porsi dimasak dan didistribusikan. '
          'Pastikan rekonsiliasi sebelum tutup hari operasi.',
      openCount: 6,
      openedAt: stamp.subtract(const Duration(hours: 1, minutes: 5)),
      scopeLabel: 'Provinsi Jawa Barat',
      assigneeName: 'Tim Audit Regional',
    ),
    aiInsight: AiInsight(
      id: 'insight_reg_001',
      tone: InsightTone.neutral,
      category: InsightCategory.forecast,
      title: 'Permintaan diperkirakan naik 4% pekan depan',
      body:
          'Pola konsumsi sekolah pasca-libur cenderung meningkat 3-5%. '
          'Sesuaikan pengadaan beras dan protein hewani.',
      confidence: 0.71,
      modelVersion: 'mbg-forecast-v0.2',
      generatedAt: stamp.subtract(const Duration(minutes: 22)),
      callToAction: 'Buka perencanaan menu',
      callToActionRoute: 'menus',
    ),
  );
}

// ---------------------------------------------------------------------------
// SPPG — SPPG Manager / Nutritionist / Kitchen Staff / Logistics / Vendor
// ---------------------------------------------------------------------------

DashboardSummary _sppgSummary(
  DashboardScope scope,
  DateTime stamp,
  int variant,
) {
  // Vendor and Kitchen Staff get an operational subset; AI insight + the
  // nutrition card belong to the manager / nutritionist lens.
  final showNutrition = scope.role == UserRole.sppgManager ||
      scope.role == UserRole.nutritionist;
  final showInsight = scope.role == UserRole.sppgManager ||
      scope.role == UserRole.nutritionist;
  final showIncident = scope.role != UserRole.vendor;

  final jitter = variant * 18;
  return DashboardSummary(
    scope: scope,
    refreshedAt: stamp,
    todayStatus: TodayStatus(
      level: TodayStatusLevel.onTrack,
      headline: 'Semua batch dapur on schedule',
      dateOps: _dateOps(stamp),
      plannedMeals: 4_200,
      deliveredMeals: 4_148 + jitter,
      consumedMeals: 3_982 + jitter,
      activeBatches: 3,
      completedBatches: 9,
      lastUpdatedAt: stamp,
    ),
    mealsDistributed: MealsDistributed(
      today: 4_148 + jitter,
      weekToDate: 28_440,
      monthToDate: 116_320,
      yearToDate: 1_398_500,
      weeklyTrend: const <int>[
        4_080,
        4_120,
        4_160,
        4_140,
        4_200,
        4_092,
        4_148,
      ],
      deltaVsYesterdayPct: 1.4,
    ),
    schoolsMonitored: const SchoolsMonitored(
      totalSchools: 18,
      servedToday: 17,
      pendingToday: 1,
      blockedToday: 0,
      coveragePct: 94.4,
    ),
    nutritionScore: showNutrition
        ? const NutritionScore(
            score: 91.0,
            grade: NutritionGrade.good,
            kcalAdequacyPct: 96.2,
            proteinAdequacyPct: 93.4,
            ironAdequacyPct: 84.7,
            calciumAdequacyPct: 87.5,
            vitaminAAdequacyPct: 89.8,
            sampledScans: 412,
            deltaVsLastWeekPct: 2.1,
          )
        : null,
    activeIncident: showIncident
        ? ActiveIncident(
            id: 'incident_sppg_001',
            severity: IncidentSeverity.info,
            category: IncidentCategory.feedbackComplaint,
            title: '2 keluhan rasa pada menu hari ini',
            description:
                'Orang tua melaporkan rasa terlalu asin. Tinjau resep '
                'tumis kangkung sebelum penyusunan menu pekan depan.',
            openCount: 2,
            openedAt: stamp.subtract(const Duration(minutes: 47)),
            scopeLabel: scope.orgUnitId ?? 'SPPG aktif',
            assigneeName: 'Ahli Gizi SPPG',
          )
        : null,
    aiInsight: showInsight
        ? AiInsight(
            id: 'insight_sppg_001',
            tone: InsightTone.warning,
            category: InsightCategory.cost,
            title: 'Biaya per porsi naik 3% pekan ini',
            body:
                'Harga telur dan minyak goreng di pemasok utama naik. '
                'Pertimbangkan rotasi vendor untuk dua bahan ini.',
            confidence: 0.68,
            modelVersion: 'mbg-insight-v0.4',
            generatedAt: stamp.subtract(const Duration(minutes: 12)),
            callToAction: 'Tinjau pemasok',
            callToActionRoute: 'vendors',
          )
        : null,
  );
}

// ---------------------------------------------------------------------------
// School — School Coordinator
// ---------------------------------------------------------------------------

DashboardSummary _schoolSummary(
  DashboardScope scope,
  DateTime stamp,
  int variant,
) {
  final jitter = variant * 4;
  return DashboardSummary(
    scope: scope,
    refreshedAt: stamp,
    todayStatus: TodayStatus(
      level: TodayStatusLevel.onTrack,
      headline: 'Makanan tiba 07:42, 412 porsi diterima',
      dateOps: _dateOps(stamp),
      plannedMeals: 420,
      deliveredMeals: 412 + jitter,
      consumedMeals: 401 + jitter,
      activeBatches: 0,
      completedBatches: 1,
      lastUpdatedAt: stamp,
    ),
    mealsDistributed: MealsDistributed(
      today: 412 + jitter,
      weekToDate: 2_064,
      monthToDate: 8_520,
      yearToDate: 102_350,
      weeklyTrend: const <int>[408, 414, 410, 416, 420, 404, 412],
      deltaVsYesterdayPct: 2.0,
    ),
    // School scope shows only its own school — schoolsMonitored is hidden.
    schoolsMonitored: null,
    nutritionScore: const NutritionScore(
      score: 89.5,
      grade: NutritionGrade.good,
      kcalAdequacyPct: 94.2,
      proteinAdequacyPct: 91.5,
      ironAdequacyPct: 82.0,
      calciumAdequacyPct: 85.6,
      vitaminAAdequacyPct: 87.8,
      sampledScans: 38,
      deltaVsLastWeekPct: 0.4,
    ),
    activeIncident: ActiveIncident(
      id: 'incident_school_001',
      severity: IncidentSeverity.info,
      category: IncidentCategory.feedbackComplaint,
      title: '1 siswa absen menerima makanan',
      description:
          'Wali kelas melaporkan 1 siswa belum mengambil porsi. '
          'Verifikasi sebelum penyaluran berikutnya.',
      openCount: 1,
      openedAt: stamp.subtract(const Duration(minutes: 18)),
      scopeLabel: scope.orgUnitId ?? 'Sekolah aktif',
    ),
    aiInsight: AiInsight(
      id: 'insight_school_001',
      tone: InsightTone.positive,
      category: InsightCategory.nutrition,
      title: 'Konsumsi protein naik 5% bulan ini',
      body:
          'Siswa kelas 4-6 mencatat peningkatan konsumsi protein. Pertahankan '
          'menu telur dan tahu pada rotasi mingguan.',
      confidence: 0.74,
      modelVersion: 'mbg-insight-v0.4',
      generatedAt: stamp.subtract(const Duration(minutes: 5)),
    ),
  );
}

// ---------------------------------------------------------------------------
// Beneficiary — Parent
// ---------------------------------------------------------------------------

DashboardSummary _beneficiarySummary(
  DashboardScope scope,
  DateTime stamp,
  int variant,
) {
  return DashboardSummary(
    scope: scope,
    refreshedAt: stamp,
    todayStatus: TodayStatus(
      level: TodayStatusLevel.onTrack,
      headline: 'Anak Anda menerima makan siang hari ini',
      dateOps: _dateOps(stamp),
      plannedMeals: 1,
      deliveredMeals: 1,
      consumedMeals: 1,
      activeBatches: 0,
      completedBatches: 1,
      lastUpdatedAt: stamp,
    ),
    // Parents don't see admin counters.
    mealsDistributed: null,
    schoolsMonitored: null,
    nutritionScore: const NutritionScore(
      score: 87.8,
      grade: NutritionGrade.good,
      kcalAdequacyPct: 92.0,
      proteinAdequacyPct: 89.4,
      ironAdequacyPct: 79.8,
      calciumAdequacyPct: 84.2,
      vitaminAAdequacyPct: 86.0,
      sampledScans: 22,
      deltaVsLastWeekPct: 1.1,
    ),
    // Incidents not surfaced to parents directly; complaints flow goes
    // through the feedback feature in Phase 7.
    activeIncident: null,
    aiInsight: AiInsight(
      id: 'insight_parent_001',
      tone: InsightTone.positive,
      category: InsightCategory.nutrition,
      title: 'Asupan zat besi anak Anda meningkat',
      body:
          'Berdasarkan 22 porsi terakhir, asupan zat besi naik 4% dibanding '
          'pekan lalu. Lanjutkan menu seimbang di rumah.',
      confidence: 0.7,
      modelVersion: 'mbg-insight-v0.4',
      generatedAt: stamp.subtract(const Duration(minutes: 9)),
    ),
  );
}

// ---------------------------------------------------------------------------
// Audit — Auditor (read-only national/regional view)
// ---------------------------------------------------------------------------

DashboardSummary _auditSummary(
  DashboardScope scope,
  DateTime stamp,
  int variant,
) {
  // Auditors see KPIs but never AI insight or incident assignment.
  final base = _nationalSummary(scope, stamp, variant);
  return DashboardSummary(
    scope: scope,
    refreshedAt: stamp,
    todayStatus: base.todayStatus,
    mealsDistributed: base.mealsDistributed,
    schoolsMonitored: base.schoolsMonitored,
    nutritionScore: base.nutritionScore,
    activeIncident: base.activeIncident,
    // Auditors are read-only so the predictive insight (which suggests an
    // action) is suppressed by design — see architecture §2 row 9.
    aiInsight: null,
  );
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String _dateOps(DateTime now) {
  final y = now.year.toString().padLeft(4, '0');
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
