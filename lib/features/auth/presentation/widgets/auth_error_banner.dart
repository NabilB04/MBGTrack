// MBGTrack — Auth error banner.
//
// Maps a domain Failure into a friendly message + recovery hint, and
// renders it as a Material 3 error surface. Centralized here so every auth
// page surfaces errors consistently.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/auth_failures.dart';

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({
    required this.failure,
    this.onDismiss,
    super.key,
  });

  final Failure failure;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = _messageFor(failure);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.error_outline_rounded,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              tooltip: 'Tutup',
              onPressed: onDismiss,
              icon: Icon(
                Icons.close_rounded,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
        ],
      ),
    );
  }

  String _messageFor(Failure f) {
    if (f is OtpFailure) {
      return f.message ?? 'Kode OTP tidak valid atau telah kedaluwarsa.';
    }
    if (f is CredentialFailure) {
      return f.message ?? 'Email atau password salah.';
    }
    if (f is RateLimitFailure) {
      return f.message ?? 'Terlalu banyak percobaan. Coba lagi nanti.';
    }
    if (f is AppCheckFailure) {
      return f.message ??
          'Perangkat Anda tidak dipercaya. Pastikan aplikasi resmi dari Play Store / App Store.';
    }
    if (f is AccountInactiveFailure) {
      return f.message ??
          'Akun ini dinonaktifkan. Hubungi admin SPPG / regional Anda.';
    }
    if (f is NoActiveRoleFailure) {
      return f.message ??
          'Akun Anda belum diberi peran. Minta SPPG manager Anda untuk menetapkan peran.';
    }
    if (f is UserProfileMissingFailure) {
      return f.message ??
          'Profil belum siap. Coba lagi dalam beberapa detik.';
    }
    if (f is NetworkFailure) {
      return f.message ?? 'Tidak ada koneksi. Periksa jaringan Anda.';
    }
    if (f is PermissionFailure) {
      return f.message ?? 'Anda tidak memiliki izin untuk tindakan ini.';
    }
    if (f is ValidationFailure) {
      return f.message ?? 'Input tidak valid.';
    }
    if (f is AuthFailure) {
      return f.message ?? 'Sesi tidak valid. Silakan masuk kembali.';
    }
    return f.message ?? 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
