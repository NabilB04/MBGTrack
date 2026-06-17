// MBGTrack — AnalyzeMeal use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_request.dart';
import 'package:mbgtrack/features/scanner/domain/entities/scan_result.dart';
import 'package:mbgtrack/features/scanner/domain/repositories/scanner_repository.dart';

class AnalyzeMeal
    implements UseCase<Either<Failure, ScanResult>, ScanRequest> {
  const AnalyzeMeal(this._repository);

  final ScannerRepository _repository;

  @override
  Future<Either<Failure, ScanResult>> call(ScanRequest params) {
    return _repository.analyze(params);
  }
}
