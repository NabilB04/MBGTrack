// MBGTrack — Auth domain barrel.
//
// Convenience re-exports for callers that want the whole domain surface
// (controllers, tests). Implementation files in the data layer should
// import the specific files they need rather than the barrel to keep
// compile graphs tight.

export 'auth_failures.dart';
export 'entities/auth_method.dart';
export 'entities/auth_session.dart';
export 'entities/auth_user.dart';
export 'entities/role_assignment.dart';
export 'entities/user_role.dart';
export 'repositories/auth_repository.dart';
export 'usecases/confirm_otp.dart';
export 'usecases/refresh_claims.dart';
export 'usecases/request_otp.dart';
export 'usecases/sign_in_with_email.dart';
export 'usecases/sign_out.dart';
export 'usecases/switch_active_role.dart';
export 'usecases/use_case.dart';
export 'usecases/watch_session.dart';
