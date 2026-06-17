// MBGTrack — Dashboard domain barrel.
//
// Public surface of the dashboard feature's domain layer. Presentation
// (controllers, pages, widgets) and tests should import this single
// file rather than reaching into entity files individually.

export 'dashboard_failures.dart';
export 'entities/active_incident.dart';
export 'entities/ai_insight.dart';
export 'entities/dashboard_scope.dart';
export 'entities/dashboard_summary.dart';
export 'entities/meals_distributed.dart';
export 'entities/nutrition_score.dart';
export 'entities/schools_monitored.dart';
export 'entities/today_status.dart';
export 'repositories/dashboard_repository.dart';
export 'usecases/load_dashboard_summary.dart';
export 'usecases/refresh_dashboard_summary.dart';
export 'usecases/watch_dashboard_summary.dart';
