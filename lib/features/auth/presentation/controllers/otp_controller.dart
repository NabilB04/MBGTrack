// MBGTrack — OTP controller.
//
// Drives the OTP verification page. State holds the active challenge,
// submission flag, the latest failure, and a resend cooldown timer.

import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/usecases/confirm_otp.dart';
import 'package:mbgtrack/features/auth/domain/usecases/request_otp.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_providers.dart';

class OtpState extends Equatable {
  const OtpState({
    required this.challenge,
    this.submitting = false,
    this.resending = false,
    this.failure,
    this.resendAvailableAt,
  });

  final OtpChallenge challenge;
  final bool submitting;
  final bool resending;
  final Failure? failure;

  /// Wall-clock at which the user may request a new SMS. `null` means the
  /// resend button is enabled.
  final DateTime? resendAvailableAt;

  bool get canResendAt => resendAvailableAt == null
      ? true
      : !DateTime.now().isBefore(resendAvailableAt!);

  Duration get remainingResendCooldown {
    final at = resendAvailableAt;
    if (at == null) return Duration.zero;
    final diff = at.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  OtpState copyWith({
    OtpChallenge? challenge,
    bool? submitting,
    bool? resending,
    Failure? failure,
    bool clearFailure = false,
    DateTime? resendAvailableAt,
    bool clearResendAt = false,
  }) {
    return OtpState(
      challenge: challenge ?? this.challenge,
      submitting: submitting ?? this.submitting,
      resending: resending ?? this.resending,
      failure: clearFailure ? null : (failure ?? this.failure),
      resendAvailableAt:
          clearResendAt ? null : (resendAvailableAt ?? this.resendAvailableAt),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        challenge,
        submitting,
        resending,
        failure,
        resendAvailableAt,
      ];
}

class OtpController extends FamilyAsyncNotifier<OtpState, OtpChallenge> {
  static const Duration _resendCooldown = Duration(seconds: 30);

  @override
  Future<OtpState> build(OtpChallenge arg) async {
    return OtpState(
      challenge: arg,
      resendAvailableAt: DateTime.now().add(_resendCooldown),
    );
  }

  Future<Either<Failure, AuthSession>> verify(String smsCode) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Left(UnknownFailure(message: 'OTP state not ready.'));
    }
    if (smsCode.trim().length < 4) {
      const f = ValidationFailure(
        code: 'invalid_code',
        message: 'Enter the SMS code we sent.',
      );
      state = AsyncData<OtpState>(
        current.copyWith(failure: f),
      );
      return const Left(f);
    }

    state = AsyncData<OtpState>(current.copyWith(
      submitting: true,
      clearFailure: true,
    ));

    final useCase = ref.read(confirmOtpProvider);
    final result = await useCase(
      ConfirmOtpParams(challenge: current.challenge, smsCode: smsCode),
    );
    result.fold(
      (Failure f) {
        state = AsyncData<OtpState>(
          current.copyWith(submitting: false, failure: f),
        );
      },
      (_) {
        // Session emission flows through authStateProvider; we just clear the
        // submitting flag so the page can show its success state.
        state = AsyncData<OtpState>(
          current.copyWith(submitting: false, clearFailure: true),
        );
      },
    );
    return result;
  }

  Future<Either<Failure, OtpChallenge>> resend() async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Left(UnknownFailure(message: 'OTP state not ready.'));
    }
    if (!current.canResendAt) {
      return const Left(ValidationFailure(
        code: 'cooldown',
        message: 'Please wait before requesting another code.',
      ));
    }
    state = AsyncData<OtpState>(current.copyWith(
      resending: true,
      clearFailure: true,
    ));

    final useCase = ref.read(requestOtpProvider);
    final result = await useCase(RequestOtpParams(
      phoneE164: current.challenge.phoneE164,
      resendToken: current.challenge.resendToken,
    ));
    result.fold(
      (Failure f) {
        state = AsyncData<OtpState>(
          current.copyWith(resending: false, failure: f),
        );
      },
      (OtpChallenge fresh) {
        state = AsyncData<OtpState>(current.copyWith(
          challenge: fresh,
          resending: false,
          clearFailure: true,
          resendAvailableAt: DateTime.now().add(_resendCooldown),
        ));
      },
    );
    return result;
  }
}

final AsyncNotifierProviderFamily<OtpController, OtpState, OtpChallenge>
    otpControllerProvider =
    AsyncNotifierProvider.family<OtpController, OtpState, OtpChallenge>(
  OtpController.new,
  name: 'otpControllerProvider',
);
