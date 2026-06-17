// MBGTrack — MenuItem DTO.
//
// Wire shape for `menuPlans/{planId}/items/{itemId}` (architecture §7.2).
// Pure data: no domain types, no Firestore SDK imports — those live in
// the mapper / datasource so the DTO can also be (de)serialized from the
// outbox and the local cache.

import 'package:equatable/equatable.dart';

class MenuItemDto extends Equatable {
  const MenuItemDto({
    required this.id,
    required this.name,
    required this.category,
    required this.portionGrams,
    required this.kcal,
    required this.proteinG,
    required this.fatG,
    required this.carbohydrateG,
    this.fiberG,
    this.ironMg,
    this.calciumMg,
    this.vitamins = const <String, double>{},
    this.foodCatalogId,
    this.photoUrl,
    this.allergens = const <String>[],
    this.isHalal = true,
    this.notes,
  });

  final String id;
  final String name;

  /// Wire string for [MenuItemCategory].
  final String category;

  final double portionGrams;
  final double kcal;
  final double proteinG;
  final double fatG;
  final double carbohydrateG;
  final double? fiberG;
  final double? ironMg;
  final double? calciumMg;

  /// Wire vitamin map keyed by [VitaminKey.wire] (e.g. "A", "B12").
  final Map<String, double> vitamins;

  final String? foodCatalogId;
  final String? photoUrl;
  final List<String> allergens;
  final bool isHalal;
  final String? notes;

  factory MenuItemDto.fromJson(Map<String, dynamic> json) {
    return MenuItemDto(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'staple',
      portionGrams: _readDouble(json['portionGrams']) ?? 0,
      kcal: _readDouble(json['kcal']) ?? 0,
      proteinG: _readDouble(json['proteinG']) ?? 0,
      fatG: _readDouble(json['fatG']) ?? 0,
      carbohydrateG: _readDouble(json['carbohydrateG']) ?? 0,
      fiberG: _readDouble(json['fiberG']),
      ironMg: _readDouble(json['ironMg']),
      calciumMg: _readDouble(json['calciumMg']),
      vitamins: _readVitamins(json['vitamins']),
      foodCatalogId: json['foodCatalogId'] as String?,
      photoUrl: json['photoUrl'] as String?,
      allergens: _readStringList(json['allergens']),
      isHalal: json['isHalal'] as bool? ?? true,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'category': category,
        'portionGrams': portionGrams,
        'kcal': kcal,
        'proteinG': proteinG,
        'fatG': fatG,
        'carbohydrateG': carbohydrateG,
        if (fiberG != null) 'fiberG': fiberG,
        if (ironMg != null) 'ironMg': ironMg,
        if (calciumMg != null) 'calciumMg': calciumMg,
        if (vitamins.isNotEmpty) 'vitamins': vitamins,
        if (foodCatalogId != null) 'foodCatalogId': foodCatalogId,
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (allergens.isNotEmpty) 'allergens': allergens,
        'isHalal': isHalal,
        if (notes != null) 'notes': notes,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        category,
        portionGrams,
        kcal,
        proteinG,
        fatG,
        carbohydrateG,
        fiberG,
        ironMg,
        calciumMg,
        vitamins,
        foodCatalogId,
        photoUrl,
        allergens,
        isHalal,
        notes,
      ];
}

double? _readDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

List<String> _readStringList(Object? v) {
  if (v is List) {
    return v.whereType<String>().toList(growable: false);
  }
  return const <String>[];
}

Map<String, double> _readVitamins(Object? v) {
  if (v is Map) {
    final out = <String, double>{};
    v.forEach((Object? key, Object? value) {
      if (key is String) {
        final d = _readDouble(value);
        if (d != null) out[key] = d;
      }
    });
    return out;
  }
  return const <String, double>{};
}
