// MBGTrack — App exception.
//
// Throwable counterpart to Failure. DataSources throw AppException; mappers
// in repositories convert them to a Failure. Keeping a separate class makes
// it cheap to wrap external SDK errors (FirebaseException, DioException,
// PlatformException) without leaking their types into the domain layer.

class AppException implements Exception {
  const AppException({
    required this.kind,
    this.message,
    this.code,
    this.cause,
    this.stackTrace,
  });

  final AppExceptionKind kind;
  final String? message;
  final String? code;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'AppException(${kind.name}, code=$code, message=$message)';
}

enum AppExceptionKind {
  network,
  timeout,
  server,
  auth,
  permission,
  validation,
  cache,
  sync,
  cancelled,
  unknown,
}
