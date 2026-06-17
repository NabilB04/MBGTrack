// MBGTrack — ScannerPage.
//
// Single shell that owns the four-stage camera flow:
//   capturing  → ScannerCameraView   (preview + shutter)
//   reviewing  → ScannerPreviewView  (accept / retake)
//   analyzing  → ScannerAnalyzingView (loading + stage hints)
//   ready      → ScannerResultView   (full result)
//   failed     → ScannerErrorView    (retry / back)
//
// Phase 5 keeps the camera surface decoupled from the camera plugin so
// the page works in widget tests + on platforms without a real camera.
// `ScannerCameraView` exposes a `onCapture` callback so the integration
// (Phase 7) can swap a real camera preview without touching the rest of
// the flow.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/scanner/presentation/controllers/scan_controller.dart';
import 'package:mbgtrack/features/scanner/presentation/views/scanner_analyzing_view.dart';
import 'package:mbgtrack/features/scanner/presentation/views/scanner_camera_view.dart';
import 'package:mbgtrack/features/scanner/presentation/views/scanner_error_view.dart';
import 'package:mbgtrack/features/scanner/presentation/views/scanner_preview_view.dart';
import 'package:mbgtrack/features/scanner/presentation/views/scanner_result_view.dart';

class ScannerPage extends ConsumerStatefulWidget {
  const ScannerPage({super.key});

  @override
  ConsumerState<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends ConsumerState<ScannerPage> {
  @override
  void initState() {
    super.initState();
    // Defer to next frame so the controller's `build()` (which reads
    // `tfliteRunnerProvider`) finishes before we transition into the
    // capturing stage.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scanControllerProvider.notifier).enterCamera();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scanControllerProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      body: SafeArea(
        child: switch (state.stage) {
          ScanStage.idle => const _BootScreen(),
          ScanStage.capturing => const ScannerCameraView(),
          ScanStage.reviewing => const ScannerPreviewView(),
          ScanStage.analyzing => const ScannerAnalyzingView(),
          ScanStage.ready => const ScannerResultView(),
          ScanStage.failed => const ScannerErrorView(),
        },
      ),
    );
  }
}

class _BootScreen extends StatelessWidget {
  const _BootScreen();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: AppSpacing.md),
          Text(
            'Memuat AI Food Scanner…',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
