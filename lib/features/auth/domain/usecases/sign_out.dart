// MBGTrack — SignOut use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';

class SignOut implements UseCase<Either<Failure, void>, NoParams> {
  const SignOut(this._repo);

  final AuthRepository _repo;

  @override
  Future<Either<Failure, void>> call(NoParams params) => _repo.signOut();
}
