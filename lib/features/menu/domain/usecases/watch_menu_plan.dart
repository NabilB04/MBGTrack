// MBGTrack — WatchMenuPlan use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';

class WatchMenuPlanParams {
  const WatchMenuPlanParams({required this.scope, required this.period});
  final MenuScope scope;
  final MenuPeriod period;
}

class WatchMenuPlan
    implements
        UseCase<Stream<Either<Failure, MenuPlan>>, WatchMenuPlanParams> {
  const WatchMenuPlan(this._repository);

  final MenuRepository _repository;

  @override
  Future<Stream<Either<Failure, MenuPlan>>> call(
    WatchMenuPlanParams params,
  ) async {
    return _repository.watchPlan(scope: params.scope, period: params.period);
  }
}
