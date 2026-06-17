// MBGTrack — Scanner domain barrel.
//
// Re-exports the public surface of the AI Food Scanner domain layer so
// feature code (controllers, widgets, tests) imports from a single path.

export 'entities/captured_image.dart';
export 'entities/food_classification.dart';
export 'entities/scan_request.dart';
export 'entities/scan_result.dart';
export 'entities/scan_score.dart';
export 'repositories/scanner_repository.dart';
export 'scanner_failures.dart';
export 'usecases/analyze_meal.dart';
export 'usecases/validate_scan_image.dart';
export 'usecases/watch_scan_history.dart';
