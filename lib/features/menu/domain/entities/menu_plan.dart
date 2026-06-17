// MBGTrack — MenuPlan (period rollup).
//
// What the repository returns for a [MenuPeriod] query: every Menu that
// falls inside the window plus a precomputed period-level summary so the
// header strip on each screen doesn't have to recompute it.

import 'package:equatable/equatable.dart';

import 'package:mbgtrack/features/menu/domain/entities/akg_indicator.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';

class MenuPlan extends Equatable {
  const MenuPlan({
    required this.period,
    required this.scope,
    required this.menus,
    required this.summary,
    required this.refreshedAt,
  });

  final MenuPeriod period;
  final MenuScope scope;

  /// Menus inside the period, sorted ascending by `dateOps`. Days with no
  /// planned menu are omitted; the UI fills the gaps with empty cells.
  final List<Menu> menus;

  final MenuPlanSummary summary;
  final DateTime refreshedAt;

  bool get isEmpty => menus.isEmpty;

  @override
  List<Object?> get props =>
      <Object?>[period, scope, menus, summary, refreshedAt];
}

/// Period-level rollup. Aggregates AKG indicator distribution + average
/// macros so the header card on the weekly / monthly pages renders without
/// running the validator client-side again.
class MenuPlanSummary extends Equatable {
  const MenuPlanSummary({
    required this.daysCovered,
    required this.daysWithMenu,
    required this.greenCount,
    required this.yellowCount,
    required this.redCount,
    required this.avgKcal,
    required this.avgProteinG,
    required this.avgFatG,
    required this.avgCarbohydrateG,
    this.avgScore,
  });

  /// Calendar days inside the period (e.g., 7 for weekly, 30/31 for monthly).
  final int daysCovered;

  /// Days that actually have a menu published. (`daysWithMenu < daysCovered`
  /// ⇒ gaps in planning.)
  final int daysWithMenu;

  final int greenCount;
  final int yellowCount;
  final int redCount;

  /// Per-day averages across the days that have a menu.
  final double avgKcal;
  final double avgProteinG;
  final double avgFatG;
  final double avgCarbohydrateG;

  /// Average AKG score (0..100) across days with menus.
  final double? avgScore;

  /// Headline indicator for the whole period: red dominates yellow which
  /// dominates green. If the period has no menus, defaults to yellow
  /// (caller should treat empty period separately for UX).
  AkgIndicator get headlineIndicator {
    if (redCount > 0) return AkgIndicator.red;
    if (yellowCount > 0) return AkgIndicator.yellow;
    return AkgIndicator.green;
  }

  /// Coverage ratio in percent (0..100).
  double get coveragePct =>
      daysCovered == 0 ? 0 : (daysWithMenu / daysCovered) * 100;

  @override
  List<Object?> get props => <Object?>[
        daysCovered,
        daysWithMenu,
        greenCount,
        yellowCount,
        redCount,
        avgKcal,
        avgProteinG,
        avgFatG,
        avgCarbohydrateG,
        avgScore,
      ];
}
