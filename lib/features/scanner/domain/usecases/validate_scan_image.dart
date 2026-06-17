// MBGTrack — ValidateScanImage use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/scanner/domain/entities/captured_image.dart';
import 'package:mbgtrack/features/scanner/domain/repositories/scanner_repository.dart';

class ValidateScanImage
    implements UseCase<Either<Failure, bool>, CapturedImage> {
  const ValidateScanImage(this._repository);

  final ScannerRepository _repository;

  @override
  Future<Either<Failure, bool>> call(CapturedImage params) {
    return _repository.validateImage(params);
  }
}
