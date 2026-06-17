// MBGTrack — RefreshClaims use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';

class RefreshClaims implements UseCase<Either<Failure, AuthSession>, NoParams> {
  const RefreshClaims(this._repo);

  final AuthRepository _repo;

  @override
  Future<Either<Failure, AuthSession>> call(NoParams params) {
    return _repo.refreshClaims();
  }
}
