// MBGTrack — Menu mappers.
//
// Convert between wire DTOs (`MenuDto` / `MenuItemDto`) and domain
// entities (`Menu` / `MenuItem` / `MealSlot`). The mapper also runs the
// AKG validator on the result so [Menu.akg] is always populated, even if
// the server hasn't pre-evaluated yet (Phase 5 Cloud Function fills
// `akgIndicator` / `akgScore`; we still re-evaluate locally for
// breakdown UI).

import 'package:mbgtrack/features/menu/data/dtos/menu_dto.dart';
import 'package:mbgtrack/features/menu/data/dtos/menu_item_dto.dart';
import 'package:mbgtrack/features/menu/data/fixtures/akg_targets.dart';
import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/meal_slot.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';
import 'package:mbgtrack/features/menu/domain/usecases/evaluate_akg.dart';

NutritionProfile menuItemNutritionFromDto(MenuItemDto dto) {
  final vits = <VitaminKey, double>{};
  dto.vitamins.forEach((String wire, double v) {
    final key = VitaminKey.fromWire(wire);
    if (key != null) vits[key] = v;
  });
  return NutritionProfile(
    kcal: dto.kcal,
    proteinG: dto.proteinG,
    fatG: dto.fatG,
    carbohydrateG: dto.carbohydrateG,
    fiberG: dto.fiberG,
    ironMg: dto.ironMg,
    calciumMg: dto.calciumMg,
    vitamins: vits,
  );
}

MenuItem menuItemFromDto(MenuItemDto dto) {
  return MenuItem(
    id: dto.id,
    name: dto.name,
    category: MenuItemCategory.fromWire(dto.category) ??
        MenuItemCategory.staple,
    portionGrams: dto.portionGrams,
    nutrition: menuItemNutritionFromDto(dto),
    foodCatalogId: dto.foodCatalogId,
    photoUrl: dto.photoUrl,
    allergens: List<String>.unmodifiable(dto.allergens),
    isHalal: dto.isHalal,
    notes: dto.notes,
  );
}

MealSlot mealSlotFromDto(MenuMealDto dto) {
  return MealSlot(
    kind: MealKind.fromWire(dto.kind) ?? MealKind.lunch,
    items: dto.items.map(menuItemFromDto).toList(growable: false),
    servedAtHHmm: dto.servedAtHHmm,
  );
}

Menu menuFromDto(MenuDto dto) {
  final ageBand = AgeBand.fromWire(dto.ageBand) ?? AgeBand.primary;
  final meals = dto.meals.map(mealSlotFromDto).toList(growable: false);

  // Re-aggregate the day total from the items so we don't trust a
  // possibly-stale server cache field.
  var total = NutritionProfile.zero;
  for (final MealSlot slot in meals) {
    total = NutritionProfile.sum(total, slot.nutrition);
  }

  // Score against the per-meal target (Phase 4 surfaces lunch only). The
  // detail UI and the AKG page need the full evaluation, not just the
  // server-stored indicator.
  final target = perMealTarget(ageBand);
  final evaluation = evaluateAkg(profile: total, target: target);

  return Menu(
    id: dto.id,
    dateOps: dto.dateOps,
    orgPath: dto.orgPath,
    sppgId: dto.sppgId,
    title: dto.title,
    ageBand: ageBand,
    meals: meals,
    status: MenuStatus.fromWire(dto.status) ?? MenuStatus.draft,
    akg: evaluation,
    heroPhotoUrl: dto.heroPhotoUrl,
    themeTag: dto.themeTag,
    estimatedCostIDR: dto.estimatedCostIDR,
    plannedPortions: dto.plannedPortions,
    allergenSummary: List<String>.unmodifiable(dto.allergenSummary),
    createdAt: dto.createdAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(dto.createdAt!),
    updatedAt: dto.updatedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(dto.updatedAt!),
  );
}

MenuItemDto menuItemToDto(MenuItem item) {
  final vits = <String, double>{};
  item.nutrition.vitamins.forEach((VitaminKey key, double v) {
    vits[key.wire] = v;
  });
  return MenuItemDto(
    id: item.id,
    name: item.name,
    category: item.category.wire,
    portionGrams: item.portionGrams,
    kcal: item.nutrition.kcal,
    proteinG: item.nutrition.proteinG,
    fatG: item.nutrition.fatG,
    carbohydrateG: item.nutrition.carbohydrateG,
    fiberG: item.nutrition.fiberG,
    ironMg: item.nutrition.ironMg,
    calciumMg: item.nutrition.calciumMg,
    vitamins: vits,
    foodCatalogId: item.foodCatalogId,
    photoUrl: item.photoUrl,
    allergens: item.allergens,
    isHalal: item.isHalal,
    notes: item.notes,
  );
}

MenuMealDto mealSlotToDto(MealSlot slot) {
  return MenuMealDto(
    kind: slot.kind.wire,
    items: slot.items.map(menuItemToDto).toList(growable: false),
    servedAtHHmm: slot.servedAtHHmm,
  );
}

MenuDto menuToDto(Menu menu) {
  return MenuDto(
    id: menu.id,
    dateOps: menu.dateOps,
    orgPath: menu.orgPath,
    sppgId: menu.sppgId,
    title: menu.title,
    ageBand: menu.ageBand.wire,
    status: menu.status.wire,
    meals: menu.meals.map(mealSlotToDto).toList(growable: false),
    akgIndicator: menu.akg.indicator.wire,
    akgScore: menu.akg.score,
    heroPhotoUrl: menu.heroPhotoUrl,
    themeTag: menu.themeTag,
    estimatedCostIDR: menu.estimatedCostIDR,
    plannedPortions: menu.plannedPortions,
    allergenSummary: menu.allergenSummary,
    createdAt: menu.createdAt?.millisecondsSinceEpoch,
    updatedAt: menu.updatedAt?.millisecondsSinceEpoch,
  );
}

/// Convenience kept on the indicator for symmetry with `MenuStatus.fromWire`.
extension AkgIndicatorParse on AkgIndicator {
  static AkgIndicator parse(String? wire) =>
      AkgIndicator.fromWire(wire) ?? AkgIndicator.yellow;
}
