// MBGTrack — ConfirmOtp use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';

class ConfirmOtpParams {
  const ConfirmOtpParams({required this.challenge, required this.smsCode});

  final OtpChallenge challenge;
  final String smsCode;
}

class ConfirmOtp
    implements UseCase<Either<Failure, AuthSession>, ConfirmOtpParams> {
  const ConfirmOtp(this._repo);

  final AuthRepository _repo;

  @override
  Future<Either<Failure, AuthSession>> call(ConfirmOtpParams params) {
    return _repo.confirmOtp(
      challenge: params.challenge,
      smsCode: params.smsCode.trim(),
    );
  }
}
