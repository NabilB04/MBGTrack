// MBGTrack — LoadMenuPlan use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';
import 'package:mbgtrack/features/menu/domain/usecases/watch_menu_plan.dart';

class LoadMenuPlan
    implements
        UseCase<Either<Failure, MenuPlan>, WatchMenuPlanParams> {
  const LoadMenuPlan(this._repository);

  final MenuRepository _repository;

  @override
  Future<Either<Failure, MenuPlan>> call(WatchMenuPlanParams params) {
    return _repository.loadPlan(scope: params.scope, period: params.period);
  }
}
