// MBGTrack — LoadMenu (single-menu) use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';

class LoadMenuParams {
  const LoadMenuParams({required this.scope, required this.menuId});
  final MenuScope scope;
  final String menuId;
}

class LoadMenu implements UseCase<Either<Failure, Menu>, LoadMenuParams> {
  const LoadMenu(this._repository);

  final MenuRepository _repository;

  @override
  Future<Either<Failure, Menu>> call(LoadMenuParams params) {
    return _repository.loadMenu(scope: params.scope, menuId: params.menuId);
  }
}
