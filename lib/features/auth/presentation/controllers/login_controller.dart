// MBGTrack — Login controller.
//
// Owns the login screen's transient state: form mode (phone | email),
// in-flight credential exchange, and the OtpChallenge handed to the OTP
// page after a successful phone request.

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/usecases/request_otp.dart';
import 'package:mbgtrack/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_providers.dart';

enum LoginMode { phone, email }

class LoginState extends Equatable {
  const LoginState({
    this.mode = LoginMode.phone,
    this.submitting = false,
    this.failure,
    this.pendingChallenge,
  });

  final LoginMode mode;
  final bool submitting;
  final Failure? failure;

  /// Set after a successful phone OTP request. The Login page reads this and
  /// navigates to /auth/otp.
  final OtpChallenge? pendingChallenge;

  LoginState copyWith({
    LoginMode? mode,
    bool? submitting,
    Failure? failure,
    bool clearFailure = false,
    OtpChallenge? pendingChallenge,
    bool clearChallenge = false,
  }) {
    return LoginState(
      mode: mode ?? this.mode,
      submitting: submitting ?? this.submitting,
      failure: clearFailure ? null : (failure ?? this.failure),
      pendingChallenge:
          clearChallenge ? null : (pendingChallenge ?? this.pendingChallenge),
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[mode, submitting, failure, pendingChallenge];
}

class LoginController extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  void setMode(LoginMode mode) {
    state = state.copyWith(mode: mode, clearFailure: true);
  }

  void clearError() => state = state.copyWith(clearFailure: true);
  void clearChallenge() => state = state.copyWith(clearChallenge: true);

  /// Validates and normalizes a phone input into strict E.164. Returns the
  /// canonical form on success, or `null` if the value is unusable.
  ///
  /// Heuristics tuned to Indonesian field reality:
  ///   - leading `+` preserved.
  ///   - leading `0` rewritten to `+62`.
  ///   - leading `62` (no `+`) rewritten to `+62`.
  ///   - everything else with a `+` and 10–15 digits accepted as-is.
  String? normalizePhone(String input) {
    final trimmed = input.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (trimmed.isEmpty) return null;
    String e164;
    if (trimmed.startsWith('+')) {
      e164 = trimmed;
    } else if (trimmed.startsWith('0')) {
      e164 = '+62${trimmed.substring(1)}';
    } else if (trimmed.startsWith('62')) {
      e164 = '+$trimmed';
    } else {
      // Treat as local Indonesian number missing the leading 0.
      e164 = '+62$trimmed';
    }
    final digitCount = e164.replaceAll(RegExp(r'\D'), '').length;
    if (digitCount < 10 || digitCount > 15) return null;
    return e164;
  }

  /// Phone OTP request. On success the [LoginState.pendingChallenge] is set
  /// and the page should navigate to /auth/otp.
  Future<Either<Failure, OtpChallenge>> requestOtp(String rawPhone) async {
    final phone = normalizePhone(rawPhone);
    if (phone == null) {
      const failure = ValidationFailure(
        code: 'invalid_phone',
        message: 'Phone number must be a valid E.164 value, e.g. +62 812 ...',
      );
      state = state.copyWith(failure: failure);
      return const Left(failure);
    }

    state = state.copyWith(submitting: true, clearFailure: true);
    final useCase = ref.read(requestOtpProvider);
    final result = await useCase(RequestOtpParams(phoneE164: phone));
    result.fold(
      (Failure f) => state = state.copyWith(submitting: false, failure: f),
      (OtpChallenge c) => state = state.copyWith(
        submitting: false,
        pendingChallenge: c,
        clearFailure: true,
      ),
    );
    return result;
  }

  /// Email + password sign-in.
  Future<Either<Failure, AuthSession>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      const failure = ValidationFailure(
        code: 'invalid_credentials',
        message: 'Email and password are required.',
      );
      state = state.copyWith(failure: failure);
      return const Left(failure);
    }
    state = state.copyWith(submitting: true, clearFailure: true);
    final useCase = ref.read(signInWithEmailProvider);
    final result = await useCase(
      SignInWithEmailParams(email: email, password: password),
    );
    result.fold(
      (Failure f) => state = state.copyWith(submitting: false, failure: f),
      (_) => state = state.copyWith(submitting: false, clearFailure: true),
    );
    return result;
  }
}

final NotifierProvider<LoginController, LoginState> loginControllerProvider =
    NotifierProvider<LoginController, LoginState>(
  LoginController.new,
  name: 'loginControllerProvider',
);
