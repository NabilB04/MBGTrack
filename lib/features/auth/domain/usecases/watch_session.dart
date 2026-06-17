// MBGTrack — WatchSession use case.
//
// Exposes the auth repository's session stream as a UseCase so presentation
// code can depend only on the domain layer.

import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';

class WatchSession {
  const WatchSession(this._repo);

  final AuthRepository _repo;

  Stream<AuthSession?> call() => _repo.watchSession();
}
