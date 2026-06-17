// MBGTrack — Menu (one operating day).
//
// A Menu is "what the SPPG plans to serve on date D". It bundles the
// meal slots, the resolved nutrition profile, the AKG evaluation, and a
// hero photo for the daily / weekly / monthly cards. Rolls up
// `menuPlans/{planId}` items for a single `dateOps` (architecture §7.2).

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/age_band.dart';
import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/meal_slot.dart';
import 'package:mbgtrack/features/menu/domain/entities/nutrition_profile.dart';

enum MenuStatus {
  /// Nutritionist still drafting.
  draft,

  /// Submitted for SPPG manager / regional approval.
  pendingApproval,

  /// Approved and published — appears in school feeds.
  approved,

  /// Pulled back (e.g., after a complaint).
  withdrawn;

  String get wire {
    switch (this) {
      case MenuStatus.draft:
        return 'draft';
      case MenuStatus.pendingApproval:
        return 'pending_approval';
      case MenuStatus.approved:
        return 'approved';
      case MenuStatus.withdrawn:
        return 'withdrawn';
    }
  }

  static MenuStatus? fromWire(String? wire) {
    if (wire == null) return null;
    for (final MenuStatus s in MenuStatus.values) {
      if (s.wire == wire) return s;
    }
    return null;
  }

  String get displayName {
    switch (this) {
      case MenuStatus.draft:
        return 'Draf';
      case MenuStatus.pendingApproval:
        return 'Menunggu persetujuan';
      case MenuStatus.approved:
        return 'Disetujui';
      case MenuStatus.withdrawn:
        return 'Ditarik';
    }
  }
}

class Menu extends Equatable {
  const Menu({
    required this.id,
    required this.dateOps,
    required this.orgPath,
    required this.sppgId,
    required this.title,
    required this.ageBand,
    required this.meals,
    required this.status,
    required this.akg,
    this.heroPhotoUrl,
    this.themeTag,
    this.estimatedCostIDR,
    this.plannedPortions,
    this.allergenSummary = const <String>[],
    this.createdAt,
    this.updatedAt,
  });

  /// `menuPlans/{planId}` doc id (or `dailyMenus/{menuId}` once Phase 5
  /// settles the collection name).
  final String id;

  /// Operating date in YYYY-MM-DD (architecture §7.4 indexing).
  final String dateOps;

  /// Materialized org path (e.g. `/ID/JB/BDG/SPPG-001`) for ABAC reads.
  final String orgPath;

  /// Owning SPPG (`sppgs/{sppgId}`).
  final String sppgId;

  /// Display title shown on cards / feeds (e.g. "Menu Sehat Senin").
  final String title;

  /// Cohort the menu was designed for. Drives which AKG target applies.
  final AgeBand ageBand;

  final List<MealSlot> meals;

  final MenuStatus status;

  /// Pre-computed AKG evaluation for the whole day's profile. The mock
  /// repo runs the validator client-side; in production the evaluation
  /// is computed by Cloud Functions when the menu is approved.
  final AkgEvaluation akg;

  /// Optional hero photo URL (Cloud Storage). Used by the menu cards.
  final String? heroPhotoUrl;

  /// Free-form theme tag for grouping (e.g. "protein hewani", "lokal").
  final String? themeTag;

  /// HPS-bounded cost estimate per portion, in IDR.
  final int? estimatedCostIDR;

  /// Forecasted number of portions to cook from this menu.
  final int? plannedPortions;

  /// Aggregated allergen list across items (deduped).
  final List<String> allergenSummary;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Day-total nutrition profile (sum of every meal slot).
  NutritionProfile get totalNutrition {
    var acc = NutritionProfile.zero;
    for (final MealSlot meal in meals) {
      acc = NutritionProfile.sum(acc, meal.nutrition);
    }
    return acc;
  }

  /// Convenience: the AKG headline indicator.
  AkgIndicator get indicator => akg.indicator;

  @override
  List<Object?> get props => <Object?>[
        id,
        dateOps,
        orgPath,
        sppgId,
        title,
        ageBand,
        meals,
        status,
        akg,
        heroPhotoUrl,
        themeTag,
        estimatedCostIDR,
        plannedPortions,
        allergenSummary,
        createdAt,
        updatedAt,
      ];
}
