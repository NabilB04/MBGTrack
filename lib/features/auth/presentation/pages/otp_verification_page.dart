// MBGTrack — OTP verification page.
//
// Receives an OtpChallenge via go_router `extra`. Lets the user enter the
// 6-digit SMS code, resends after a cooldown, and on success the auth
// stream emits a session — AuthGuard handles redirection to /home.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/presentation/controllers/otp_controller.dart';
import 'package:mbgtrack/features/auth/presentation/widgets/auth_error_banner.dart';

class OtpVerificationPage extends ConsumerStatefulWidget {
  const OtpVerificationPage({required this.challenge, super.key});

  final OtpChallenge challenge;

  @override
  ConsumerState<OtpVerificationPage> createState() =>
      _OtpVerificationPageState();
}

class _OtpVerificationPageState extends ConsumerState<OtpVerificationPage> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state =
        ref.watch(otpControllerProvider(widget.challenge));
    final controller =
        ref.read(otpControllerProvider(widget.challenge).notifier);

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi OTP')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.lg,
          ),
          child: state.when(
            data: (OtpState s) => _OtpForm(
              state: s,
              codeController: _codeController,
              onSubmit: () => controller.verify(_codeController.text),
              onResend: controller.resend,
              theme: theme,
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object err, StackTrace _) => Center(
              child: Text('Tidak dapat memuat OTP: $err'),
            ),
          ),
        ),
      ),
    );
  }
}

class _OtpForm extends StatelessWidget {
  const _OtpForm({
    required this.state,
    required this.codeController,
    required this.onSubmit,
    required this.onResend,
    required this.theme,
  });

  final OtpState state;
  final TextEditingController codeController;
  final VoidCallback onSubmit;
  final Future<void> Function() onResend;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final cooldown = state.remainingResendCooldown.inSeconds;
    final canResend = state.canResendAt && !state.resending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Masukkan kode 6-digit',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Kami mengirim SMS ke ${state.challenge.phoneE164}.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (state.failure != null) ...<Widget>[
          AuthErrorBanner(failure: state.failure!),
          const SizedBox(height: AppSpacing.lg),
        ],
        TextField(
          controller: codeController,
          enabled: !state.submitting,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          autofocus: true,
          maxLength: 6,
          style: theme.textTheme.displayMedium?.copyWith(letterSpacing: 8),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          autofillHints: const <String>[AutofillHints.oneTimeCode],
          decoration: const InputDecoration(
            counterText: '',
            hintText: '••••••',
          ),
          onSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: state.submitting ? null : onSubmit,
          icon: state.submitting
              ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.verified_user_rounded),
          label: Text(state.submitting ? 'Memverifikasi…' : 'Verifikasi'),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: TextButton.icon(
            onPressed: canResend ? () => onResend() : null,
            icon: state.resending
                ? const SizedBox(
                    width: 14, height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
            label: Text(
              canResend
                  ? 'Kirim ulang kode'
                  : 'Kirim ulang dalam ${cooldown}s',
            ),
          ),
        ),
      ],
    );
  }
}
