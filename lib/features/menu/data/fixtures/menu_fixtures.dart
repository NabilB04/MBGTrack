// MBGTrack — Menu fixture builder.
//
// Phase 4 ships without `menuPlans/{planId}` reads. The mock repository
// pulls deterministic, realistic Indonesian school lunch menus from this
// catalog, evaluates them against the AKG validator, and returns the
// resulting [Menu] / [MenuPlan] for the requested period.
//
// Determinism: the same `dateOps + sppgId + ageBand` combo always yields
// the same menu, so widget tests and golden tests stay stable. Variation
// across days comes from a small rotation seeded by the day of the year.
//
// Catalog sourced from common SPPG menus (nasi + lauk hewani + lauk
// nabati + sayur + buah + susu/jus). Numbers are conservative
// per-portion estimates; full TKPI lookups land in Phase 5.

import 'package:mbgtrack/features/menu/data/fixtures/akg_targets.dart';
import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/meal_slot.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/menu/domain/usecases/evaluate_akg.dart';

/// Builds a Menu for a single date. Returns `null` for dates the rotation
/// chooses to leave empty (e.g., weekends in school-year scopes) so the
/// UI can render the gap honestly.
Menu? buildMockMenuForDate({
  required DateTime date,
  required MenuScope scope,
  AgeBand ageBand = AgeBand.primary,
}) {
  // Skip Sundays (school program runs Mon-Sat in most regions).
  if (date.weekday == DateTime.sunday) return null;

  final dateOps = _formatDateOps(date);
  final sppgId = scope.sppgId ?? 'sppg-mock-001';
  final id = 'menu_${sppgId}_$dateOps';

  // Rotate through 6 patterns by day-of-year mod 6 so the same date
  // always renders the same menu.
  final rotation = _dayOfYear(date) % _menuRotation.length;
  final pattern = _menuRotation[rotation];

  // Some days are deliberately under-target (red) and others
  // marginally short (yellow) so the indicator chip exercises every
  // branch without random noise.
  final scaling = pattern.scaling;
  final lunchItems = pattern.builders
      .map((MenuItem Function() b) => _scaleItem(b(), scaling))
      .toList(growable: false);

  final lunch = MealSlot(
    kind: MealKind.lunch,
    items: lunchItems,
    servedAtHHmm: '11:30',
  );
  final meals = <MealSlot>[lunch];

  final dailyNutrition = lunch.nutrition;

  // Score against the *daily* AKG target — Phase 4 surfaces the lunch as
  // a single meal and the validator scales internally. We use the daily
  // target divided by portionsPerDay so a typical compliant lunch lands
  // around the green threshold.
  final target = perMealTarget(ageBand);
  final akg = evaluateAkg(profile: dailyNutrition, target: target);

  final allergens = <String>{
    for (final MenuItem it in lunchItems) ...it.allergens,
  }.toList()
    ..sort();

  return Menu(
    id: id,
    dateOps: dateOps,
    orgPath: scope.orgPath,
    sppgId: sppgId,
    title: pattern.title,
    ageBand: ageBand,
    meals: meals,
    status: MenuStatus.approved,
    akg: akg,
    heroPhotoUrl: pattern.heroPhotoUrl,
    themeTag: pattern.themeTag,
    estimatedCostIDR: pattern.estimatedCostIDR,
    plannedPortions: 420,
    allergenSummary: allergens,
    createdAt: date.subtract(const Duration(days: 7)),
    updatedAt: date.subtract(const Duration(days: 1)),
  );
}

/// Builds a [MenuPlan] for the given [period]. Iterates every date in the
/// window and stitches the daily fixture into a plan summary.
MenuPlan buildMockMenuPlan({
  required MenuScope scope,
  required MenuPeriod period,
  AgeBand ageBand = AgeBand.primary,
  DateTime? now,
}) {
  final start = _parseDateOps(period.startDateOps);
  final end = _parseDateOps(period.endDateOps);

  final menus = <Menu>[];
  var totalKcal = 0.0;
  var totalProtein = 0.0;
  var totalFat = 0.0;
  var totalCarb = 0.0;
  var totalScore = 0.0;
  var green = 0;
  var yellow = 0;
  var red = 0;

  var cursor = start;
  var daysCovered = 0;
  while (!cursor.isAfter(end)) {
    daysCovered++;
    final m = buildMockMenuForDate(date: cursor, scope: scope, ageBand: ageBand);
    if (m != null) {
      menus.add(m);
      final n = m.totalNutrition;
      totalKcal += n.kcal;
      totalProtein += n.proteinG;
      totalFat += n.fatG;
      totalCarb += n.carbohydrateG;
      totalScore += m.akg.score;
      switch (m.akg.indicator) {
        case AkgIndicator.green:
          green++;
        case AkgIndicator.yellow:
          yellow++;
        case AkgIndicator.red:
          red++;
      }
    }
    cursor = cursor.add(const Duration(days: 1));
  }

  final daysWithMenu = menus.length;
  final summary = MenuPlanSummary(
    daysCovered: daysCovered,
    daysWithMenu: daysWithMenu,
    greenCount: green,
    yellowCount: yellow,
    redCount: red,
    avgKcal: daysWithMenu == 0 ? 0 : totalKcal / daysWithMenu,
    avgProteinG: daysWithMenu == 0 ? 0 : totalProtein / daysWithMenu,
    avgFatG: daysWithMenu == 0 ? 0 : totalFat / daysWithMenu,
    avgCarbohydrateG: daysWithMenu == 0 ? 0 : totalCarb / daysWithMenu,
    avgScore: daysWithMenu == 0 ? null : totalScore / daysWithMenu,
  );

  return MenuPlan(
    period: period,
    scope: scope,
    menus: menus,
    summary: summary,
    refreshedAt: now ?? DateTime.now(),
  );
}

// ---------------------------------------------------------------------------
// Catalog
// ---------------------------------------------------------------------------

class _MenuPattern {
  const _MenuPattern({
    required this.title,
    required this.themeTag,
    required this.estimatedCostIDR,
    required this.heroPhotoUrl,
    required this.builders,
    this.scaling = 1.0,
  });
  final String title;
  final String themeTag;
  final int estimatedCostIDR;
  final String? heroPhotoUrl;
  final List<MenuItem Function()> builders;

  /// 1.0 produces a green-band lunch; 0.85 yellow; 0.65 red. Lets the
  /// fixture exercise every indicator branch deterministically.
  final double scaling;
}

final List<_MenuPattern> _menuRotation = <_MenuPattern>[
  _MenuPattern(
    title: 'Nasi + Telur Balado + Tumis Kangkung',
    themeTag: 'protein hewani',
    estimatedCostIDR: 12500,
    heroPhotoUrl: null,
    builders: <MenuItem Function()>[
      _nasiPutih,
      _telurBalado,
      _tumisKangkung,
      _tahuGoreng,
      _pisang,
    ],
  ),
  _MenuPattern(
    title: 'Nasi + Ayam Suwir + Sayur Bayam',
    themeTag: 'protein hewani',
    estimatedCostIDR: 14200,
    heroPhotoUrl: null,
    builders: <MenuItem Function()>[
      _nasiPutih,
      _ayamSuwir,
      _sayurBayam,
      _tempeOrek,
      _jeruk,
    ],
  ),
  _MenuPattern(
    title: 'Nasi + Ikan Goreng + Sup Wortel',
    themeTag: 'protein laut',
    estimatedCostIDR: 13800,
    heroPhotoUrl: null,
    builders: <MenuItem Function()>[
      _nasiPutih,
      _ikanGoreng,
      _supWortel,
      _tahuGoreng,
      _semangka,
    ],
  ),
  _MenuPattern(
    // Slightly under target — yellow band.
    title: 'Nasi + Tempe Mendoan + Sayur Asem',
    themeTag: 'protein nabati',
    estimatedCostIDR: 9500,
    heroPhotoUrl: null,
    scaling: 0.85,
    builders: <MenuItem Function()>[
      _nasiPutih,
      _tempeOrek,
      _sayurBayam,
      _pisang,
    ],
  ),
  _MenuPattern(
    title: 'Nasi + Daging Semur + Capcay',
    themeTag: 'protein hewani',
    estimatedCostIDR: 16500,
    heroPhotoUrl: null,
    builders: <MenuItem Function()>[
      _nasiPutih,
      _dagingSemur,
      _capcay,
      _tahuGoreng,
      _jeruk,
    ],
  ),
  _MenuPattern(
    // Notably under target — red band. Reproduces a worst-case rotation
    // (vendor short-shipped protein) so reviewers can see the "Belum
    // memenuhi" indicator without hunting for the right day.
    title: 'Nasi + Tahu + Sayur Sop (porsi terbatas)',
    themeTag: 'darurat pasokan',
    estimatedCostIDR: 7800,
    heroPhotoUrl: null,
    scaling: 0.65,
    builders: <MenuItem Function()>[
      _nasiPutih,
      _tahuGoreng,
      _supWortel,
    ],
  ),
];

// ---------------------------------------------------------------------------
// Item builders. Numbers are per-portion estimates.
// ---------------------------------------------------------------------------

MenuItem _nasiPutih() => MenuItem(
      id: 'nasi_putih',
      name: 'Nasi Putih',
      category: MenuItemCategory.staple,
      portionGrams: 200,
      foodCatalogId: 'TKPI_RICE_WHITE',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 260,
        proteinG: 5,
        fatG: 0.5,
        carbohydrateG: 57,
        fiberG: 0.6,
        ironMg: 0.2,
        calciumMg: 10,
      ),
    );

MenuItem _telurBalado() => MenuItem(
      id: 'telur_balado',
      name: 'Telur Balado',
      category: MenuItemCategory.animalProtein,
      portionGrams: 80,
      foodCatalogId: 'TKPI_EGG_BALADO',
      allergens: const <String>['telur'],
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 165,
        proteinG: 12,
        fatG: 11,
        carbohydrateG: 4,
        fiberG: 0.4,
        ironMg: 1.2,
        calciumMg: 45,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 110,
          VitaminKey.b12: 0.8,
          VitaminKey.d: 1.2,
        },
      ),
    );

MenuItem _ayamSuwir() => MenuItem(
      id: 'ayam_suwir',
      name: 'Ayam Suwir Bumbu Kuning',
      category: MenuItemCategory.animalProtein,
      portionGrams: 90,
      foodCatalogId: 'TKPI_CHICKEN_SHREDDED',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 195,
        proteinG: 22,
        fatG: 10,
        carbohydrateG: 3,
        fiberG: 0.3,
        ironMg: 1.0,
        calciumMg: 18,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 60,
          VitaminKey.b12: 0.4,
          VitaminKey.b6: 0.6,
        },
      ),
    );

MenuItem _ikanGoreng() => MenuItem(
      id: 'ikan_goreng',
      name: 'Ikan Kembung Goreng',
      category: MenuItemCategory.animalProtein,
      portionGrams: 80,
      foodCatalogId: 'TKPI_FISH_FRIED',
      allergens: const <String>['ikan'],
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 175,
        proteinG: 20,
        fatG: 9,
        carbohydrateG: 1,
        fiberG: 0,
        ironMg: 1.4,
        calciumMg: 65,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 50,
          VitaminKey.b12: 1.6,
          VitaminKey.d: 8,
        },
      ),
    );

MenuItem _dagingSemur() => MenuItem(
      id: 'daging_semur',
      name: 'Semur Daging Sapi',
      category: MenuItemCategory.animalProtein,
      portionGrams: 80,
      foodCatalogId: 'TKPI_BEEF_STEW',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 220,
        proteinG: 19,
        fatG: 14,
        carbohydrateG: 5,
        fiberG: 0.2,
        ironMg: 2.4,
        calciumMg: 22,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 30,
          VitaminKey.b12: 1.8,
          VitaminKey.b6: 0.5,
        },
      ),
    );

MenuItem _tempeOrek() => MenuItem(
      id: 'tempe_orek',
      name: 'Tempe Orek Manis',
      category: MenuItemCategory.plantProtein,
      portionGrams: 60,
      foodCatalogId: 'TKPI_TEMPE_OREK',
      allergens: const <String>['kedelai'],
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 145,
        proteinG: 11,
        fatG: 8,
        carbohydrateG: 9,
        fiberG: 2.4,
        ironMg: 1.8,
        calciumMg: 95,
        vitamins: <VitaminKey, double>{
          VitaminKey.b1: 0.2,
          VitaminKey.b9: 35,
        },
      ),
    );

MenuItem _tahuGoreng() => MenuItem(
      id: 'tahu_goreng',
      name: 'Tahu Goreng',
      category: MenuItemCategory.plantProtein,
      portionGrams: 60,
      foodCatalogId: 'TKPI_TAHU_FRIED',
      allergens: const <String>['kedelai'],
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 110,
        proteinG: 9,
        fatG: 7,
        carbohydrateG: 4,
        fiberG: 1.2,
        ironMg: 1.4,
        calciumMg: 130,
      ),
    );

MenuItem _tumisKangkung() => MenuItem(
      id: 'tumis_kangkung',
      name: 'Tumis Kangkung',
      category: MenuItemCategory.vegetable,
      portionGrams: 80,
      foodCatalogId: 'TKPI_KANGKUNG_TUMIS',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 65,
        proteinG: 2.2,
        fatG: 3.5,
        carbohydrateG: 6,
        fiberG: 2.0,
        ironMg: 1.8,
        calciumMg: 75,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 280,
          VitaminKey.c: 25,
          VitaminKey.k: 70,
        },
      ),
    );

MenuItem _sayurBayam() => MenuItem(
      id: 'sayur_bayam',
      name: 'Sayur Bayam Bening',
      category: MenuItemCategory.vegetable,
      portionGrams: 90,
      foodCatalogId: 'TKPI_BAYAM_BENING',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 55,
        proteinG: 3,
        fatG: 1,
        carbohydrateG: 8,
        fiberG: 2.6,
        ironMg: 2.4,
        calciumMg: 90,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 320,
          VitaminKey.c: 28,
          VitaminKey.k: 110,
          VitaminKey.b9: 60,
        },
      ),
    );

MenuItem _supWortel() => MenuItem(
      id: 'sup_wortel',
      name: 'Sup Wortel & Buncis',
      category: MenuItemCategory.soup,
      portionGrams: 100,
      foodCatalogId: 'TKPI_SOUP_VEG',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 70,
        proteinG: 2.4,
        fatG: 2,
        carbohydrateG: 11,
        fiberG: 2.2,
        ironMg: 0.8,
        calciumMg: 38,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 360,
          VitaminKey.c: 14,
          VitaminKey.k: 22,
        },
      ),
    );

MenuItem _capcay() => MenuItem(
      id: 'capcay',
      name: 'Capcay Sayuran',
      category: MenuItemCategory.vegetable,
      portionGrams: 110,
      foodCatalogId: 'TKPI_CAPCAY',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 95,
        proteinG: 3.5,
        fatG: 4,
        carbohydrateG: 12,
        fiberG: 3.2,
        ironMg: 1.4,
        calciumMg: 60,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 240,
          VitaminKey.c: 30,
          VitaminKey.k: 45,
        },
      ),
    );

MenuItem _pisang() => MenuItem(
      id: 'pisang',
      name: 'Pisang Ambon',
      category: MenuItemCategory.fruit,
      portionGrams: 100,
      foodCatalogId: 'TKPI_PISANG_AMBON',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 90,
        proteinG: 1.1,
        fatG: 0.3,
        carbohydrateG: 23,
        fiberG: 2.6,
        ironMg: 0.3,
        calciumMg: 5,
        vitamins: <VitaminKey, double>{
          VitaminKey.c: 8,
          VitaminKey.b6: 0.4,
        },
      ),
    );

MenuItem _jeruk() => MenuItem(
      id: 'jeruk',
      name: 'Jeruk Manis',
      category: MenuItemCategory.fruit,
      portionGrams: 100,
      foodCatalogId: 'TKPI_JERUK_MANIS',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 47,
        proteinG: 0.9,
        fatG: 0.1,
        carbohydrateG: 12,
        fiberG: 2.4,
        ironMg: 0.1,
        calciumMg: 40,
        vitamins: <VitaminKey, double>{
          VitaminKey.c: 53,
          VitaminKey.b9: 30,
        },
      ),
    );

MenuItem _semangka() => MenuItem(
      id: 'semangka',
      name: 'Semangka',
      category: MenuItemCategory.fruit,
      portionGrams: 120,
      foodCatalogId: 'TKPI_SEMANGKA',
      photoUrl: null,
      nutrition: const NutritionProfile(
        kcal: 36,
        proteinG: 0.7,
        fatG: 0.2,
        carbohydrateG: 9,
        fiberG: 0.5,
        ironMg: 0.3,
        calciumMg: 8,
        vitamins: <VitaminKey, double>{
          VitaminKey.a: 340,
          VitaminKey.c: 9,
        },
      ),
    );

MenuItem _scaleItem(MenuItem item, double factor) {
  if (factor == 1.0) return item;
  final n = item.nutrition;
  final scaledVits = <VitaminKey, double>{};
  n.vitamins.forEach((VitaminKey k, double v) => scaledVits[k] = v * factor);
  return MenuItem(
    id: item.id,
    name: item.name,
    category: item.category,
    portionGrams: item.portionGrams * factor,
    foodCatalogId: item.foodCatalogId,
    photoUrl: item.photoUrl,
    allergens: item.allergens,
    isHalal: item.isHalal,
    notes: item.notes,
    nutrition: NutritionProfile(
      kcal: n.kcal * factor,
      proteinG: n.proteinG * factor,
      fatG: n.fatG * factor,
      carbohydrateG: n.carbohydrateG * factor,
      fiberG: n.fiberG == null ? null : n.fiberG! * factor,
      ironMg: n.ironMg == null ? null : n.ironMg! * factor,
      calciumMg: n.calciumMg == null ? null : n.calciumMg! * factor,
      vitamins: scaledVits,
    ),
  );
}

// ---------------------------------------------------------------------------
// Date helpers
// ---------------------------------------------------------------------------

String _formatDateOps(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime _parseDateOps(String s) {
  final parts = s.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

int _dayOfYear(DateTime d) {
  final start = DateTime(d.year);
  return d.difference(start).inDays + 1;
}
