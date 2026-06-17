// MBGTrack — Food catalog fixtures.
//
// Phase 5 ships without `foodCatalog/{foodId}` reads. The mock
// classifier maps its predicted labels through this table to resolve
// per-100g nutrition profiles + the right [`MenuItemCategory`]. When
// the live catalog reads land in Phase 7+, this fixture is deleted and
// the mapper switches to the Firestore datasource — the wire keys here
// are deliberately the same as `foodCatalogId` so the swap is mechanical.

import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

class FoodCatalogEntry {
  const FoodCatalogEntry({
    required this.id,
    required this.label,
    required this.category,
    required this.per100g,
    this.allergens = const <String>[],
    this.isHalal = true,
  });

  /// `foodCatalog/{foodId}` doc id.
  final String id;

  /// Display label as it shows up on the result page.
  final String label;

  /// Plate role for AKG weighting.
  final MenuItemCategory category;

  /// Nutrition per 100 grams (TKPI normalization). The classifier
  /// scales to the predicted portion before returning.
  final NutritionProfile per100g;

  final List<String> allergens;
  final bool isHalal;

  /// Returns this entry's nutrition profile scaled to [grams].
  NutritionProfile nutritionForPortion(double grams) {
    final factor = grams / 100;
    final vits = <VitaminKey, double>{};
    per100g.vitamins.forEach((VitaminKey k, double v) => vits[k] = v * factor);
    return NutritionProfile(
      kcal: per100g.kcal * factor,
      proteinG: per100g.proteinG * factor,
      fatG: per100g.fatG * factor,
      carbohydrateG: per100g.carbohydrateG * factor,
      fiberG: per100g.fiberG == null ? null : per100g.fiberG! * factor,
      ironMg: per100g.ironMg == null ? null : per100g.ironMg! * factor,
      calciumMg: per100g.calciumMg == null ? null : per100g.calciumMg! * factor,
      vitamins: vits,
    );
  }
}

/// Lookup by classifier label. Production swaps to a Firestore-backed
/// repo with locale-aware aliases.
FoodCatalogEntry? foodCatalogByLabel(String label) {
  return _foodCatalog[label.toLowerCase()];
}

/// All entries — used by the mock classifier when seeding random outputs
/// for tests.
List<FoodCatalogEntry> get foodCatalogAll =>
    List<FoodCatalogEntry>.unmodifiable(_foodCatalog.values);

final Map<String, FoodCatalogEntry> _foodCatalog = <String, FoodCatalogEntry>{
  'nasi_putih': const FoodCatalogEntry(
    id: 'TKPI_RICE_WHITE',
    label: 'Nasi Putih',
    category: MenuItemCategory.staple,
    per100g: NutritionProfile(
      kcal: 130,
      proteinG: 2.5,
      fatG: 0.3,
      carbohydrateG: 28,
      fiberG: 0.3,
      ironMg: 0.1,
      calciumMg: 5,
    ),
  ),
  'nasi_merah': const FoodCatalogEntry(
    id: 'TKPI_RICE_BROWN',
    label: 'Nasi Merah',
    category: MenuItemCategory.staple,
    per100g: NutritionProfile(
      kcal: 110,
      proteinG: 2.6,
      fatG: 0.9,
      carbohydrateG: 23,
      fiberG: 1.8,
      ironMg: 0.4,
      calciumMg: 10,
    ),
  ),
  'telur_balado': const FoodCatalogEntry(
    id: 'TKPI_EGG_BALADO',
    label: 'Telur Balado',
    category: MenuItemCategory.animalProtein,
    allergens: <String>['telur'],
    per100g: NutritionProfile(
      kcal: 205,
      proteinG: 15,
      fatG: 14,
      carbohydrateG: 5,
      ironMg: 1.5,
      calciumMg: 56,
      vitamins: <VitaminKey, double>{
        VitaminKey.a: 138,
        VitaminKey.b12: 1,
        VitaminKey.d: 1.5,
      },
    ),
  ),
  'ayam_goreng': const FoodCatalogEntry(
    id: 'TKPI_CHICKEN_FRIED',
    label: 'Ayam Goreng',
    category: MenuItemCategory.animalProtein,
    per100g: NutritionProfile(
      kcal: 240,
      proteinG: 27,
      fatG: 14,
      carbohydrateG: 1,
      ironMg: 1.2,
      calciumMg: 20,
      vitamins: <VitaminKey, double>{
        VitaminKey.b12: 0.5,
        VitaminKey.b6: 0.7,
      },
    ),
  ),
  'ikan_kembung_goreng': const FoodCatalogEntry(
    id: 'TKPI_FISH_FRIED',
    label: 'Ikan Kembung Goreng',
    category: MenuItemCategory.animalProtein,
    allergens: <String>['ikan'],
    per100g: NutritionProfile(
      kcal: 220,
      proteinG: 25,
      fatG: 12,
      carbohydrateG: 1,
      ironMg: 1.8,
      calciumMg: 80,
      vitamins: <VitaminKey, double>{
        VitaminKey.b12: 2,
        VitaminKey.d: 10,
      },
    ),
  ),
  'tahu_goreng': const FoodCatalogEntry(
    id: 'TKPI_TAHU_FRIED',
    label: 'Tahu Goreng',
    category: MenuItemCategory.plantProtein,
    allergens: <String>['kedelai'],
    per100g: NutritionProfile(
      kcal: 185,
      proteinG: 15,
      fatG: 12,
      carbohydrateG: 6,
      fiberG: 2,
      ironMg: 2.4,
      calciumMg: 220,
    ),
  ),
  'tempe_orek': const FoodCatalogEntry(
    id: 'TKPI_TEMPE_OREK',
    label: 'Tempe Orek',
    category: MenuItemCategory.plantProtein,
    allergens: <String>['kedelai'],
    per100g: NutritionProfile(
      kcal: 245,
      proteinG: 18,
      fatG: 13,
      carbohydrateG: 15,
      fiberG: 4,
      ironMg: 2.8,
      calciumMg: 158,
      vitamins: <VitaminKey, double>{
        VitaminKey.b1: 0.3,
        VitaminKey.b9: 60,
      },
    ),
  ),
  'tumis_kangkung': const FoodCatalogEntry(
    id: 'TKPI_KANGKUNG_TUMIS',
    label: 'Tumis Kangkung',
    category: MenuItemCategory.vegetable,
    per100g: NutritionProfile(
      kcal: 80,
      proteinG: 2.7,
      fatG: 4.4,
      carbohydrateG: 7.5,
      fiberG: 2.5,
      ironMg: 2.2,
      calciumMg: 95,
      vitamins: <VitaminKey, double>{
        VitaminKey.a: 350,
        VitaminKey.c: 30,
        VitaminKey.k: 90,
      },
    ),
  ),
  'sayur_bayam': const FoodCatalogEntry(
    id: 'TKPI_BAYAM_BENING',
    label: 'Sayur Bayam',
    category: MenuItemCategory.vegetable,
    per100g: NutritionProfile(
      kcal: 60,
      proteinG: 3.3,
      fatG: 1.1,
      carbohydrateG: 9,
      fiberG: 2.9,
      ironMg: 2.7,
      calciumMg: 100,
      vitamins: <VitaminKey, double>{
        VitaminKey.a: 360,
        VitaminKey.c: 30,
        VitaminKey.k: 122,
      },
    ),
  ),
  'pisang_ambon': const FoodCatalogEntry(
    id: 'TKPI_PISANG_AMBON',
    label: 'Pisang Ambon',
    category: MenuItemCategory.fruit,
    per100g: NutritionProfile(
      kcal: 90,
      proteinG: 1.1,
      fatG: 0.3,
      carbohydrateG: 23,
      fiberG: 2.6,
      ironMg: 0.3,
      calciumMg: 5,
      vitamins: <VitaminKey, double>{
        VitaminKey.c: 9,
        VitaminKey.b6: 0.4,
      },
    ),
  ),
  'jeruk_manis': const FoodCatalogEntry(
    id: 'TKPI_JERUK_MANIS',
    label: 'Jeruk Manis',
    category: MenuItemCategory.fruit,
    per100g: NutritionProfile(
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
  ),
  'susu_uht': const FoodCatalogEntry(
    id: 'TKPI_SUSU_UHT',
    label: 'Susu UHT',
    category: MenuItemCategory.dairy,
    allergens: <String>['susu'],
    per100g: NutritionProfile(
      kcal: 60,
      proteinG: 3.2,
      fatG: 3.3,
      carbohydrateG: 4.6,
      ironMg: 0,
      calciumMg: 120,
      vitamins: <VitaminKey, double>{
        VitaminKey.a: 50,
        VitaminKey.b12: 0.4,
        VitaminKey.d: 1,
      },
    ),
  ),
};
