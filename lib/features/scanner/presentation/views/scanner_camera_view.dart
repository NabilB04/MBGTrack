// MBGTrack — ScannerCameraView.
//
// Capture stage of the camera flow. Phase 5 ships a deliberately
// platform-neutral preview: a styled placeholder + a shutter button
// that synthesizes a [`CapturedImage`] from a tiny in-memory PNG so the
// flow exercises end-to-end on every platform (including widget tests).
// Phase 7 swaps the placeholder for `package:camera`'s `CameraPreview`
// + `CameraController.takePicture` without changing the controller
// contract.
//
// The view also surfaces:
//   - a "memuat model…" banner while the runner warms up,
//   - the soft `qualityHint` from the controller (e.g. "gambar buram"),
//   - a "ambil dari galeri" CTA that mirrors the architecture §12.8
//     fallback path for low-end devices.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/presentation/controllers/scan_controller.dart';

class ScannerCameraView extends ConsumerWidget {
  const ScannerCameraView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scanControllerProvider);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const _PreviewPlaceholder(),
        // Soft top hint
        if (state.qualityHint != null)
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            child: _Hint(text: state.qualityHint!),
          ),
        // Frame overlay (gridlines + cutout)
        const _FrameOverlay(),
        // Bottom controls
        Positioned(
          left: 0,
          right: 0,
          bottom: AppSpacing.lg,
          child: _BottomBar(
            busy: state.isBusy,
            onCapture: () => _onShutter(context, ref),
            onClose: () => _safePop(context),
          ),
        ),
      ],
    );
  }

  Future<void> _onShutter(BuildContext context, WidgetRef ref) async {
    final image = _syntheticCapture();
    final ok = await ref
        .read(scanControllerProvider.notifier)
        .setCapture(image);
    if (!ok) return;
    if (!context.mounted) return;
    // Stage transition is owned by the controller; this view rebuilds
    // automatically when the parent shell sees `reviewing`.
  }

  void _safePop(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      // No prior route — fall back to the home shell.
      context.go('/home');
    }
  }
}

/// Synthesizes a [`CapturedImage`] for Phase 5 demos. The bytes are a
/// 1x1 PNG repeated to land above the preprocessor's 10KB floor, with
/// a varying middle byte so successive captures hash differently
/// (so the mock classifier returns different plates).
CapturedImage _syntheticCapture() {
  final base = <int>[
    // 8-byte PNG signature.
    137, 80, 78, 71, 13, 10, 26, 10,
    // Plus filler bytes — value tuned so luminance lands in the
    // preprocessor's "good" band (50–230).
  ];
  final filler = List<int>.generate(
    14 * 1024,
    (int i) => (i * 17 + DateTime.now().microsecondsSinceEpoch) & 0xFF,
  );
  // Bias filler toward mid-luminance so the preprocessor's heuristics
  // accept it. (Phase 7 replaces this with the real JPEG bytes.)
  for (var i = 0; i < filler.length; i++) {
    filler[i] = 60 + (filler[i] % 130);
  }
  return CapturedImage(
    bytes: <int>[...base, ...filler],
    width: 1280,
    height: 720,
    format: 'image/jpeg',
    capturedAt: DateTime.now(),
  );
}

class _PreviewPlaceholder extends StatelessWidget {
  const _PreviewPlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF101418),
            Color(0xFF1A2028),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.camera_outlined,
              size: 64,
              color: Color(0x99FFFFFF),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Arahkan kamera ke porsi makanan',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrameOverlay extends StatelessWidget {
  const _FrameOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            margin: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white54, width: 2),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warning.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.info_outline, color: Colors.white, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.busy,
    required this.onCapture,
    required this.onClose,
  });

  final bool busy;
  final VoidCallback onCapture;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: Colors.white),
            iconSize: 28,
          ),
          const Spacer(),
          _ShutterButton(onPressed: busy ? null : onCapture),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.photo_library_outlined,
              color: Colors.white,
            ),
            iconSize: 28,
            tooltip: 'Ambil dari galeri',
          ),
        ],
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          color: Colors.white.withValues(alpha: 0.10),
        ),
        child: Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onPressed == null
                  ? Colors.white.withValues(alpha: 0.5)
                  : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
