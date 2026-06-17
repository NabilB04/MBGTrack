// MBGTrack — Menu DTO.
//
// Wire shape for `menuPlans/{planId}` (architecture §7.2 + §7.3 menuPlans
// row). One Menu per `dateOps` per SPPG. Items are stored as a
// subcollection on Firestore but flattened into the DTO here so the
// mapper can rebuild [Menu] in a single pass.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/data/dtos/menu_item_dto.dart';

class MenuDto extends Equatable {
  const MenuDto({
    required this.id,
    required this.dateOps,
    required this.orgPath,
    required this.sppgId,
    required this.title,
    required this.ageBand,
    required this.status,
    required this.meals,
    this.akgIndicator,
    this.akgScore,
    this.heroPhotoUrl,
    this.themeTag,
    this.estimatedCostIDR,
    this.plannedPortions,
    this.allergenSummary = const <String>[],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String dateOps;
  final String orgPath;
  final String sppgId;
  final String title;

  /// Wire string for [AgeBand].
  final String ageBand;

  /// Wire string for [MenuStatus].
  final String status;

  final List<MenuMealDto> meals;

  /// Server-evaluated indicator + score (Phase 5 Cloud Function output).
  /// Phase 4 fixtures evaluate client-side and round-trip through these
  /// fields so the DTO shape doesn't need to change.
  final String? akgIndicator;
  final double? akgScore;

  final String? heroPhotoUrl;
  final String? themeTag;
  final int? estimatedCostIDR;
  final int? plannedPortions;
  final List<String> allergenSummary;

  /// Server timestamps (epoch ms in JSON, Timestamp on Firestore).
  final int? createdAt;
  final int? updatedAt;

  factory MenuDto.fromJson(Map<String, dynamic> json) {
    return MenuDto(
      id: json['id'] as String,
      dateOps: json['dateOps'] as String,
      orgPath: json['orgPath'] as String? ?? '/',
      sppgId: json['sppgId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      ageBand: json['ageBand'] as String? ?? 'primary',
      status: json['status'] as String? ?? 'draft',
      meals: (json['meals'] as List?)
              ?.whereType<Map>()
              .map((Map e) => MenuMealDto.fromJson(Map<String, dynamic>.from(e)))
              .toList(growable: false) ??
          const <MenuMealDto>[],
      akgIndicator: json['akgIndicator'] as String?,
      akgScore: (json['akgScore'] as num?)?.toDouble(),
      heroPhotoUrl: json['heroPhotoUrl'] as String?,
      themeTag: json['themeTag'] as String?,
      estimatedCostIDR: (json['estimatedCostIDR'] as num?)?.toInt(),
      plannedPortions: (json['plannedPortions'] as num?)?.toInt(),
      allergenSummary: (json['allergenSummary'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[],
      createdAt: (json['createdAt'] as num?)?.toInt(),
      updatedAt: (json['updatedAt'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'dateOps': dateOps,
        'orgPath': orgPath,
        'sppgId': sppgId,
        'title': title,
        'ageBand': ageBand,
        'status': status,
        'meals': meals.map((MenuMealDto m) => m.toJson()).toList(),
        if (akgIndicator != null) 'akgIndicator': akgIndicator,
        if (akgScore != null) 'akgScore': akgScore,
        if (heroPhotoUrl != null) 'heroPhotoUrl': heroPhotoUrl,
        if (themeTag != null) 'themeTag': themeTag,
        if (estimatedCostIDR != null) 'estimatedCostIDR': estimatedCostIDR,
        if (plannedPortions != null) 'plannedPortions': plannedPortions,
        if (allergenSummary.isNotEmpty) 'allergenSummary': allergenSummary,
        if (createdAt != null) 'createdAt': createdAt,
        if (updatedAt != null) 'updatedAt': updatedAt,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        dateOps,
        orgPath,
        sppgId,
        title,
        ageBand,
        status,
        meals,
        akgIndicator,
        akgScore,
        heroPhotoUrl,
        themeTag,
        estimatedCostIDR,
        plannedPortions,
        allergenSummary,
        createdAt,
        updatedAt,
      ];
}

class MenuMealDto extends Equatable {
  const MenuMealDto({
    required this.kind,
    required this.items,
    this.servedAtHHmm,
  });

  /// Wire string for [MealKind].
  final String kind;
  final List<MenuItemDto> items;
  final String? servedAtHHmm;

  factory MenuMealDto.fromJson(Map<String, dynamic> json) {
    return MenuMealDto(
      kind: json['kind'] as String? ?? 'lunch',
      items: (json['items'] as List?)
              ?.whereType<Map>()
              .map(
                (Map e) => MenuItemDto.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList(growable: false) ??
          const <MenuItemDto>[],
      servedAtHHmm: json['servedAtHHmm'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'kind': kind,
        'items': items.map((MenuItemDto i) => i.toJson()).toList(),
        if (servedAtHHmm != null) 'servedAtHHmm': servedAtHHmm,
      };

  @override
  List<Object?> get props => <Object?>[kind, items, servedAtHHmm];
}
