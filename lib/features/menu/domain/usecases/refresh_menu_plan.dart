// MBGTrack — RefreshMenuPlan use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';
import 'package:mbgtrack/features/menu/domain/usecases/watch_menu_plan.dart';

class RefreshMenuPlan
    implements
        UseCase<Either<Failure, MenuPlan>, WatchMenuPlanParams> {
  const RefreshMenuPlan(this._repository);

  final MenuRepository _repository;

  @override
  Future<Either<Failure, MenuPlan>> call(WatchMenuPlanParams params) {
    return _repository.refreshPlan(scope: params.scope, period: params.period);
  }
}
