// MBGTrack — WatchScanHistory use case.

import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';
import 'package:mbgtrack/features/scanner/domain/repositories/scanner_repository.dart';

class WatchScanHistory {
  const WatchScanHistory(this._repository);

  final ScannerRepository _repository;

  Stream<List<ScanResult>> call() => _repository.watchHistory();
}
