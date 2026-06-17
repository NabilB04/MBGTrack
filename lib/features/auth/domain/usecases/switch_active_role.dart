// MBGTrack — SwitchActiveRole use case.
//
// Used by the role-switcher in the app shell when a user holds more than
// one assignment (e.g., a Regional Admin who also covers a province as a
// Nutritionist).

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';

class SwitchActiveRoleParams {
  const SwitchActiveRoleParams({required this.assignment});
  final RoleAssignment assignment;
}

class SwitchActiveRole
    implements UseCase<Either<Failure, AuthSession>, SwitchActiveRoleParams> {
  const SwitchActiveRole(this._repo);

  final AuthRepository _repo;

  @override
  Future<Either<Failure, AuthSession>> call(SwitchActiveRoleParams params) {
    return _repo.switchActiveRole(params.assignment);
  }
}
