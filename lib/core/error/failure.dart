// MBGTrack — Failure type.
//
// Sealed result-channel type returned by repositories and use cases. Pairs
// well with `dartz`'s Either (Either<Failure, T>) and Riverpod's AsyncValue.
// Phase 1 only defines the taxonomy; per-feature failures live in their
// respective domain layers.

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure({this.message, this.code, this.cause});

  final String? message;
  final String? code;
  final Object? cause;

  @override
  List<Object?> get props => <Object?>[runtimeType, message, code];
}

/// Connectivity / transport problems (offline, timeout, DNS).
class NetworkFailure extends Failure {
  const NetworkFailure({super.message, super.code, super.cause});
}

/// Server returned an error or invariant violation.
class ServerFailure extends Failure {
  const ServerFailure({super.message, super.code, super.cause});
}

/// Identity / token problems (expired, missing, App Check rejected).
class AuthFailure extends Failure {
  const AuthFailure({super.message, super.code, super.cause});
}

/// Caller lacks the role/orgPath scope required.
class PermissionFailure extends Failure {
  const PermissionFailure({super.message, super.code, super.cause});
}

/// Input validation rejected by client or server.
class ValidationFailure extends Failure {
  const ValidationFailure({super.message, super.code, super.cause});
}

/// Local persistence failure (Isar/Hive read/write/migration).
class CacheFailure extends Failure {
  const CacheFailure({super.message, super.code, super.cause});
}

/// Sync engine couldn't reconcile (conflict not auto-resolvable).
class SyncFailure extends Failure {
  const SyncFailure({super.message, super.code, super.cause});
}

/// Unknown / unmapped error. Always preserve the cause for telemetry.
class UnknownFailure extends Failure {
  const UnknownFailure({super.message, super.code, super.cause});
}
