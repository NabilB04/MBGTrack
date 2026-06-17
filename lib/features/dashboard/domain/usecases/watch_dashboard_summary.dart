// MBGTrack — WatchDashboardSummary use case.
//
// Streams the dashboard projection for the given scope. The controller
// converts the Either-stream into AsyncValue<DashboardSummary>.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_scope.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mbgtrack/features/dashboard/domain/repositories/dashboard_repository.dart';

class WatchDashboardSummary
    implements
        UseCase<Stream<Either<Failure, DashboardSummary>>, DashboardScope> {
  const WatchDashboardSummary(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Stream<Either<Failure, DashboardSummary>>> call(
    DashboardScope params,
  ) async {
    return _repository.watchSummary(params);
  }
}
