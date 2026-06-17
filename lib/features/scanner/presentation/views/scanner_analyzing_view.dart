// MBGTrack — ScannerAnalyzingView.
//
// Shown while the classifier + scoring pipeline runs. Renders a friendly
// loading state with three progressive copy lines so the operator knows
// the app isn't frozen on a slow device.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';

class ScannerAnalyzingView extends StatefulWidget {
  const ScannerAnalyzingView({super.key});

  @override
  State<ScannerAnalyzingView> createState() => _ScannerAnalyzingViewState();
}

class _ScannerAnalyzingViewState extends State<ScannerAnalyzingView> {
  static const List<String> _stages = <String>[
    'Memproses gambar…',
    'Mengidentifikasi makanan di plate…',
    'Menghitung gizi & skor AKG…',
  ];

  int _stageIdx = 0;

  @override
  void initState() {
    super.initState();
    _tickStages();
  }

  Future<void> _tickStages() async {
    for (var i = 0; i < _stages.length - 1; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() => _stageIdx = i + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(
              width: 64,
              height: 64,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 5,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              _stages[_stageIdx],
              key: ValueKey<int>(_stageIdx),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Pemrosesan dilakukan langsung di perangkat (on-device).',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
