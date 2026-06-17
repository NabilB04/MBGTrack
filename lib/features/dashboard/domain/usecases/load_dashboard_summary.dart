// MBGTrack — LoadDashboardSummary use case.
//
// Returns a single snapshot of the dashboard projection for [scope].
// Used during warm-start (splash → home) so the first paint doesn't
// wait for the live stream's first frame.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/repositories/dashboard_repository.dart';

class LoadDashboardSummary
    implements
        UseCase<Either<Failure, DashboardSummary>, DashboardScope> {
  const LoadDashboardSummary(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, DashboardSummary>> call(DashboardScope params) {
    return _repository.loadSummary(params);
  }
}
