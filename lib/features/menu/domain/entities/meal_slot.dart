// MBGTrack — MealSlot.
//
// A single eating occasion in a day (breakfast / lunch / snack). Rolls up
// 1..N [MenuItem]s into one nutrition profile. The MBG program serves
// primarily lunch but the model supports multi-meal days for pesantren
// pilots (architecture §1.1 — schools, pesantren, posyandu).

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/menu_item.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

enum MealKind {
  breakfast,
  lunch,
  snack,
  dinner;

  String get wire {
    switch (this) {
      case MealKind.breakfast:
        return 'breakfast';
      case MealKind.lunch:
        return 'lunch';
      case MealKind.snack:
        return 'snack';
      case MealKind.dinner:
        return 'dinner';
    }
  }

  static MealKind? fromWire(String? wire) {
    if (wire == null) return null;
    for (final MealKind k in MealKind.values) {
      if (k.wire == wire) return k;
    }
    return null;
  }

  String get displayName {
    switch (this) {
      case MealKind.breakfast:
        return 'Sarapan';
      case MealKind.lunch:
        return 'Makan Siang';
      case MealKind.snack:
        return 'Kudapan';
      case MealKind.dinner:
        return 'Makan Malam';
    }
  }
}

class MealSlot extends Equatable {
  const MealSlot({
    required this.kind,
    required this.items,
    this.servedAtHHmm,
  });

  final MealKind kind;
  final List<MenuItem> items;

  /// Scheduled serving time, "HH:mm" 24h. Optional because not every
  /// SPPG fixes a strict slot.
  final String? servedAtHHmm;

  /// Aggregated nutrition for the whole slot.
  NutritionProfile get nutrition {
    var acc = NutritionProfile.zero;
    for (final MenuItem item in items) {
      acc = NutritionProfile.sum(acc, item.nutrition);
    }
    return acc;
  }

  @override
  List<Object?> get props => <Object?>[kind, items, servedAtHHmm];
}
