// MBGTrack — SignInWithEmail use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';

class SignInWithEmailParams {
  const SignInWithEmailParams({required this.email, required this.password});
  final String email;
  final String password;
}

class SignInWithEmail
    implements UseCase<Either<Failure, AuthSession>, SignInWithEmailParams> {
  const SignInWithEmail(this._repo);

  final AuthRepository _repo;

  @override
  Future<Either<Failure, AuthSession>> call(SignInWithEmailParams params) {
    return _repo.signInWithEmail(
      email: params.email.trim(),
      password: params.password,
    );
  }
}
