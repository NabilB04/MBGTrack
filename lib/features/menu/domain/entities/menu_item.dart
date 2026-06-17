// MBGTrack — MenuItem entity.
//
// One physical food on the plate (e.g. "Nasi Putih", "Telur Balado").
// Multiple items roll up into a [MealSlot]; multiple meal slots make a
// [Menu]. Maps to `menuPlans/{planId}/items/{itemId}` in
// architecture §7.2 / §7.3.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

class MenuItem extends Equatable {
  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.portionGrams,
    required this.nutrition,
    this.foodCatalogId,
    this.photoUrl,
    this.allergens = const <String>[],
    this.isHalal = true,
    this.notes,
  });

  /// Stable id within the menu plan. Mirrors `items/{itemId}`.
  final String id;

  /// Display name (e.g. "Nasi Merah", "Tumis Kangkung").
  final String name;

  /// Nutritional role on the plate. The validator weights protein and
  /// vegetable categories higher when scoring AKG.
  final MenuItemCategory category;

  /// Per-portion weight (grams). Used by both the cost projector
  /// (architecture §6.3) and the AKG validator (per-portion adequacy).
  final double portionGrams;

  /// Per-portion nutrition profile.
  final NutritionProfile nutrition;

  /// Optional reference into `foodCatalog/{foodId}` so analytics can
  /// reconcile a menu against TKPI master data.
  final String? foodCatalogId;

  /// Cloud Storage URL or `gs://` path. Optional — many plans are
  /// drafted before a photo exists.
  final String? photoUrl;

  /// Allergen tags ("kacang", "telur", "susu"…). Sourced from the food
  /// catalog when available.
  final List<String> allergens;

  final bool isHalal;

  final String? notes;

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        category,
        portionGrams,
        nutrition,
        foodCatalogId,
        photoUrl,
        allergens,
        isHalal,
        notes,
      ];
}

enum MenuItemCategory {
  /// Staple carbs (nasi, jagung, ubi).
  staple,

  /// Animal protein (telur, ayam, ikan, daging).
  animalProtein,

  /// Plant protein (tahu, tempe, kacang).
  plantProtein,

  /// Vegetables.
  vegetable,

  /// Fruit.
  fruit,

  /// Dairy / fortified drink.
  dairy,

  /// Soup / broth.
  soup,

  /// Sambal / condiment.
  condiment,

  /// Snack / dessert.
  snack;

  String get wire {
    switch (this) {
      case MenuItemCategory.staple:
        return 'staple';
      case MenuItemCategory.animalProtein:
        return 'animal_protein';
      case MenuItemCategory.plantProtein:
        return 'plant_protein';
      case MenuItemCategory.vegetable:
        return 'vegetable';
      case MenuItemCategory.fruit:
        return 'fruit';
      case MenuItemCategory.dairy:
        return 'dairy';
      case MenuItemCategory.soup:
        return 'soup';
      case MenuItemCategory.condiment:
        return 'condiment';
      case MenuItemCategory.snack:
        return 'snack';
    }
  }

  static MenuItemCategory? fromWire(String? wire) {
    if (wire == null) return null;
    for (final MenuItemCategory c in MenuItemCategory.values) {
      if (c.wire == wire) return c;
    }
    return null;
  }

  String get displayName {
    switch (this) {
      case MenuItemCategory.staple:
        return 'Makanan pokok';
      case MenuItemCategory.animalProtein:
        return 'Lauk hewani';
      case MenuItemCategory.plantProtein:
        return 'Lauk nabati';
      case MenuItemCategory.vegetable:
        return 'Sayur';
      case MenuItemCategory.fruit:
        return 'Buah';
      case MenuItemCategory.dairy:
        return 'Susu / olahan';
      case MenuItemCategory.soup:
        return 'Kuah / sup';
      case MenuItemCategory.condiment:
        return 'Sambal / pelengkap';
      case MenuItemCategory.snack:
        return 'Kudapan';
    }
  }
}
