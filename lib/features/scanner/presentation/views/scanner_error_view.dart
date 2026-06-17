// MBGTrack — ScannerErrorView.
//
// Terminal stage of the camera flow when something hard-failed (camera
// permission denied, classifier crash, model unavailable). Phase 5
// surfaces the failure code + a localized one-liner and offers retry /
// back-to-camera.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/scanner/domain/scanner_failures.dart';
import 'package:mbgtrack/features/scanner/presentation/controllers/scan_controller.dart';

class ScannerErrorView extends ConsumerWidget {
  const ScannerErrorView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scanControllerProvider);
    final failure = state.failure;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.danger,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _title(failure),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _description(failure),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
            onPressed: () =>
                ref.read(scanControllerProvider.notifier).enterCamera(),
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            onPressed: () => _safePop(context),
            child: const Text('Kembali'),
          ),
        ],
      ),
    );
  }

  String _title(Failure? failure) {
    if (failure is CameraPermissionFailure) return 'Akses kamera ditolak';
    if (failure is CameraCaptureFailure) return 'Kamera bermasalah';
    if (failure is ImageQualityFailure) return 'Gambar tidak bisa diproses';
    if (failure is ModelUnavailableFailure) return 'Model AI belum siap';
    if (failure is ClassifierFailure) return 'Inferensi gagal';
    if (failure is NutritionLookupFailure) return 'Nutrisi tidak dikenali';
    return 'Terjadi kesalahan';
  }

  String _description(Failure? failure) {
    if (failure is CameraPermissionFailure) {
      return 'Aktifkan izin kamera di pengaturan perangkat lalu coba lagi.';
    }
    if (failure is CameraCaptureFailure) {
      return 'Perangkat tidak dapat mengambil gambar. Restart aplikasi atau gunakan perangkat lain.';
    }
    if (failure is ImageQualityFailure) {
      return failure.message ??
          'Gambar terlalu gelap atau buram. Coba dengan pencahayaan lebih baik.';
    }
    if (failure is ModelUnavailableFailure) {
      return 'Model belum dimuat. Pastikan koneksi internet untuk mengunduh model versi terbaru.';
    }
    if (failure is ClassifierFailure) {
      return 'Pemrosesan AI gagal. Tutup aplikasi lain di latar belakang lalu coba lagi.';
    }
    return failure?.message ?? 'Periksa koneksi atau coba ambil gambar ulang.';
  }

  void _safePop(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/home');
    }
  }
}
