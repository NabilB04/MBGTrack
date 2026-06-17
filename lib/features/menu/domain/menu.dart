// MBGTrack — Menu domain barrel.
//
// Re-exports the public surface of the menu domain layer so feature code
// (controllers, widgets, tests) imports from a single path.

export 'entities/age_band.dart';
export 'entities/akg_indicator.dart';
export 'entities/akg_target.dart';
export 'entities/meal_slot.dart';
export 'entities/menu.dart';
export 'entities/menu_item.dart';
export 'entities/menu_period.dart';
export 'entities/menu_plan.dart';
export 'entities/menu_scope.dart';
export 'entities/nutrition_profile.dart';
export 'menu_failures.dart';
export 'repositories/menu_repository.dart';
export 'usecases/evaluate_akg.dart';
export 'usecases/load_menu.dart';
export 'usecases/load_menu_plan.dart';
export 'usecases/refresh_menu_plan.dart';
export 'usecases/watch_menu_plan.dart';
