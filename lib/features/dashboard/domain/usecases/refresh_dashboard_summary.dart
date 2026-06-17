// MBGTrack — RefreshDashboardSummary use case.
//
// Forces a re-read bypassing any cache. Wired to pull-to-refresh on the
// home page; controllers report progress through a transient AsyncLoading
// without dropping the previous payload.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/repositories/dashboard_repository.dart';

class RefreshDashboardSummary
    implements
        UseCase<Either<Failure, DashboardSummary>, DashboardScope> {
  const RefreshDashboardSummary(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, DashboardSummary>> call(DashboardScope params) {
    return _repository.refreshSummary(params);
  }
}
