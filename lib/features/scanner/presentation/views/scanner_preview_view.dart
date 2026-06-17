// MBGTrack — ScannerPreviewView.
//
// Review stage of the camera flow. Lets the operator confirm or retake
// the captured image before kicking off the analyzer.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/scanner/presentation/controllers/scan_controller.dart';

class ScannerPreviewView extends ConsumerWidget {
  const ScannerPreviewView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: <Widget>[
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFF1B7F4F),
                  Color(0xFF2A9D8F),
                ],
              ),
            ),
            alignment: Alignment.center,
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.image_outlined, color: Colors.white, size: 56),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pratinjau foto siap dianalisis',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  ),
                  onPressed: () =>
                      ref.read(scanControllerProvider.notifier).retake(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Ambil ulang'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  ),
                  onPressed: () => ref
                      .read(scanControllerProvider.notifier)
                      .analyze(),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Analisis'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
