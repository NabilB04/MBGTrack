// MBGTrack — RequestOtp use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';

class RequestOtpParams {
  const RequestOtpParams({required this.phoneE164, this.resendToken});

  /// Phone number in strict E.164 form, e.g. `+6281234567890`. The Login
  /// page is responsible for normalizing user input before invoking.
  final String phoneE164;

  /// Optional token returned by a prior OTP request, used to suppress an
  /// extra reCAPTCHA challenge on resend.
  final int? resendToken;
}

class RequestOtp
    implements UseCase<Either<Failure, OtpChallenge>, RequestOtpParams> {
  const RequestOtp(this._repo);

  final AuthRepository _repo;

  @override
  Future<Either<Failure, OtpChallenge>> call(RequestOtpParams params) {
    return _repo.requestOtp(
      phoneE164: params.phoneE164,
      resendToken: params.resendToken,
    );
  }
}
