// MBGTrack — LoginController unit tests.
//
// Uses a hand-rolled fake AuthRepository so the controller logic is tested
// in isolation. Pulls in the Riverpod ProviderContainer per architecture
// §10.3 testing pattern.

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/auth_failures.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_method.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_user.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/entities/user_role.dart';
import 'package:mbgtrack/features/auth/presentation/controllers/login_controller.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_providers.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  late ProviderContainer container;
  late FakeAuthRepository fake;

  setUp(() {
    fake = FakeAuthRepository();
    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);
  });

  group('normalizePhone', () {
    test('rewrites leading 0 to +62', () {
      final controller = container.read(loginControllerProvider.notifier);
      expect(controller.normalizePhone('081234567890'), '+6281234567890');
    });

    test('preserves explicit + prefix', () {
      final controller = container.read(loginControllerProvider.notifier);
      expect(controller.normalizePhone('+6281234567890'), '+6281234567890');
    });

    test('accepts 62-prefixed without plus and adds it', () {
      final controller = container.read(loginControllerProvider.notifier);
      expect(controller.normalizePhone('6281234567890'), '+6281234567890');
    });

    test('strips spaces and dashes and parens', () {
      final controller = container.read(loginControllerProvider.notifier);
      expect(
        controller.normalizePhone('+62 (812) 3456-7890'),
        '+6281234567890',
      );
    });

    test('rejects too-short input', () {
      final controller = container.read(loginControllerProvider.notifier);
      expect(controller.normalizePhone('081'), isNull);
    });

    test('rejects empty / whitespace-only input', () {
      final controller = container.read(loginControllerProvider.notifier);
      expect(controller.normalizePhone(''), isNull);
      expect(controller.normalizePhone('   '), isNull);
    });
  });

  group('requestOtp', () {
    test('produces a pending challenge on success', () async {
      fake.otpResult = Right(OtpChallenge(
        verificationId: 'vid-1',
        phoneE164: '+6281234567890',
        resendToken: null,
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      ));
      final controller = container.read(loginControllerProvider.notifier);
      final result = await controller.requestOtp('081234567890');
      expect(result.isRight(), isTrue);
      expect(
        container.read(loginControllerProvider).pendingChallenge,
        isNotNull,
      );
    });

    test('surfaces ValidationFailure for malformed phone w/o calling repo',
        () async {
      final controller = container.read(loginControllerProvider.notifier);
      final result = await controller.requestOtp('xx');
      expect(result.isLeft(), isTrue);
      expect(fake.requestOtpCalls, 0);
      expect(
        container.read(loginControllerProvider).failure,
        isA<ValidationFailure>(),
      );
    });

    test('forwards repo OtpFailure to state', () async {
      fake.otpResult = const Left(
        OtpFailure(code: 'too-many-requests', message: 'rate limited'),
      );
      final controller = container.read(loginControllerProvider.notifier);
      final result = await controller.requestOtp('+6281234567890');
      expect(result.isLeft(), isTrue);
      expect(
        container.read(loginControllerProvider).failure,
        isA<OtpFailure>(),
      );
    });
  });

  group('signInWithEmail', () {
    test('rejects empty fields without calling repo', () async {
      final controller = container.read(loginControllerProvider.notifier);
      final result = await controller.signInWithEmail(
        email: '',
        password: '',
      );
      expect(result.isLeft(), isTrue);
      expect(fake.signInWithEmailCalls, 0);
    });

    test('forwards to repo and clears submitting on success', () async {
      fake.signInResult = Right(_stubSession());
      final controller = container.read(loginControllerProvider.notifier);
      final result = await controller.signInWithEmail(
        email: 'admin@bgn.go.id',
        password: 'password123',
      );
      expect(result.isRight(), isTrue);
      expect(container.read(loginControllerProvider).submitting, isFalse);
      expect(fake.signInWithEmailCalls, 1);
    });

    test('surfaces CredentialFailure to state on repo failure', () async {
      fake.signInResult = const Left(
        CredentialFailure(code: 'wrong-password'),
      );
      final controller = container.read(loginControllerProvider.notifier);
      await controller.signInWithEmail(
        email: 'admin@bgn.go.id',
        password: 'badpassword',
      );
      expect(
        container.read(loginControllerProvider).failure,
        isA<CredentialFailure>(),
      );
    });
  });

  group('mode toggle', () {
    test('clearing mode also clears the previous error', () {
      final controller = container.read(loginControllerProvider.notifier);
      controller.setMode(LoginMode.email);
      expect(container.read(loginControllerProvider).mode, LoginMode.email);
      expect(container.read(loginControllerProvider).failure, isNull);
    });
  });
}

AuthSession _stubSession() {
  final assignment = RoleAssignment(
    id: 'r1',
    userId: 'u1',
    role: UserRole.sppgManager,
    orgUnitId: 'sppg-001',
    orgPath: '/ID/JB/BDG/SPPG-001',
    validFrom: DateTime.utc(2025),
  );
  final user = AuthUser(
    id: 'u1',
    displayName: 'Tester',
    status: UserStatus.active,
    assignments: <RoleAssignment>[assignment],
    activeAssignment: assignment,
  );
  return AuthSession(
    user: user,
    method: AuthMethod.emailPassword,
    issuedAt: DateTime.now(),
    tokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
  );
}
