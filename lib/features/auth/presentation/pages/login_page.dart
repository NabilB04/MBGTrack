// MBGTrack — Login page.
//
// Top-level identity surface (architecture §6.1). Two modes:
//   1. Phone OTP — the default for field roles. Submitting normalizes the
//      number to E.164 and asks the backend for an OTP challenge, then
//      pushes /auth/otp.
//   2. Email + password — primary for desktop / admin / nutritionist /
//      auditor / vendor flows.
//
// SSO Pusat IT and biometric quick-unlock are wired in Phase 10; this page
// already declares the surface area so navigation links can land in the
// correct place.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/router/routes.dart';
import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/presentation/controllers/login_controller.dart';
import 'package:mbgtrack/features/auth/presentation/widgets/auth_error_banner.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _showPassword = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginControllerProvider);
    final controller = ref.read(loginControllerProvider.notifier);

    // Push to OTP page once the controller produces a challenge.
    ref.listen<LoginState>(loginControllerProvider, (prev, next) {
      final challenge = next.pendingChallenge;
      if (challenge != null && challenge != prev?.pendingChallenge) {
        controller.clearChallenge();
        context.pushNamed(
          AppRouteNames.authOtp,
          extra: challenge,
        );
      }
    });

    final theme = Theme.of(context);
    final media = MediaQuery.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: media.size.width >= AppBreakpoints.tablet ? 460 : 600,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xxl,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Icon(
                      Icons.restaurant_menu_rounded,
                      size: 56,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Masuk MBGTrack',
                      style: theme.textTheme.displayMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Gunakan akun yang diberikan oleh SPPG / regional admin Anda.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _ModeSelector(
                      mode: state.mode,
                      onChanged: (LoginMode mode) {
                        controller.setMode(mode);
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (state.failure != null) ...<Widget>[
                      AuthErrorBanner(
                        failure: state.failure!,
                        onDismiss: controller.clearError,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (state.mode == LoginMode.phone)
                      _PhoneForm(
                        controller: _phoneController,
                        submitting: state.submitting,
                        onSubmit: _submitPhone,
                      )
                    else
                      _EmailForm(
                        emailController: _emailController,
                        passwordController: _passwordController,
                        showPassword: _showPassword,
                        submitting: state.submitting,
                        onTogglePassword: () =>
                            setState(() => _showPassword = !_showPassword),
                        onSubmit: _submitEmail,
                      ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Dengan masuk Anda menyetujui ketentuan privasi BGN '
                      '(UU PDP).',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitPhone() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(loginControllerProvider.notifier)
        .requestOtp(_phoneController.text);
  }

  Future<void> _submitEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final result = await ref
        .read(loginControllerProvider.notifier)
        .signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
    result.fold((Failure _) {}, (_) {
      // Auth state stream + AuthGuard will redirect to /home on success.
    });
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({required this.mode, required this.onChanged});

  final LoginMode mode;
  final ValueChanged<LoginMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<LoginMode>(
      segments: const <ButtonSegment<LoginMode>>[
        ButtonSegment<LoginMode>(
          value: LoginMode.phone,
          icon: Icon(Icons.phone_iphone_rounded),
          label: Text('Phone OTP'),
        ),
        ButtonSegment<LoginMode>(
          value: LoginMode.email,
          icon: Icon(Icons.alternate_email_rounded),
          label: Text('Email'),
        ),
      ],
      selected: <LoginMode>{mode},
      onSelectionChanged: (Set<LoginMode> set) => onChanged(set.first),
    );
  }
}

class _PhoneForm extends StatelessWidget {
  const _PhoneForm({
    required this.controller,
    required this.submitting,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool submitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextFormField(
          controller: controller,
          enabled: !submitting,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.go,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-() ]')),
            LengthLimitingTextInputFormatter(20),
          ],
          decoration: const InputDecoration(
            labelText: 'Nomor HP',
            hintText: '+62 8xx xxxx xxxx',
            prefixIcon: Icon(Icons.phone_rounded),
          ),
          autofillHints: const <String>[AutofillHints.telephoneNumber],
          validator: (String? value) {
            final v = (value ?? '').trim();
            if (v.isEmpty) return 'Nomor HP wajib diisi';
            final digits = v.replaceAll(RegExp(r'\D'), '');
            if (digits.length < 9) return 'Nomor HP terlalu pendek';
            return null;
          },
          onFieldSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: submitting ? null : onSubmit,
          icon: submitting
              ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_rounded),
          label: Text(submitting ? 'Mengirim OTP…' : 'Kirim kode OTP'),
        ),
      ],
    );
  }
}

class _EmailForm extends StatelessWidget {
  const _EmailForm({
    required this.emailController,
    required this.passwordController,
    required this.showPassword,
    required this.submitting,
    required this.onTogglePassword,
    required this.onSubmit,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool showPassword;
  final bool submitting;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextFormField(
          controller: emailController,
          enabled: !submitting,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const <String>[AutofillHints.email, AutofillHints.username],
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'nama@bgn.go.id',
            prefixIcon: Icon(Icons.alternate_email_rounded),
          ),
          validator: (String? value) {
            final v = (value ?? '').trim();
            if (v.isEmpty) return 'Email wajib diisi';
            if (!v.contains('@') || !v.contains('.')) {
              return 'Format email tidak valid';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: passwordController,
          enabled: !submitting,
          obscureText: !showPassword,
          textInputAction: TextInputAction.go,
          autofillHints: const <String>[AutofillHints.password],
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_rounded),
            suffixIcon: IconButton(
              tooltip: showPassword ? 'Sembunyikan password' : 'Tampilkan password',
              icon: Icon(showPassword
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded),
              onPressed: onTogglePassword,
            ),
          ),
          validator: (String? value) {
            final v = value ?? '';
            if (v.isEmpty) return 'Password wajib diisi';
            if (v.length < 8) return 'Minimal 8 karakter';
            return null;
          },
          onFieldSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: submitting ? null : onSubmit,
          icon: submitting
              ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.login_rounded),
          label: Text(submitting ? 'Masuk…' : 'Masuk'),
        ),
      ],
    );
  }
}
