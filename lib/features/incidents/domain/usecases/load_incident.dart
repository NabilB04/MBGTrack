// MBGTrack — LoadIncident use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/repositories/incident_repository.dart';

class LoadIncidentParams {
  const LoadIncidentParams({required this.scope, required this.incidentId});
  final IncidentScope scope;
  final String incidentId;
}

class LoadIncident
    implements UseCase<Either<Failure, Incident>, LoadIncidentParams> {
  const LoadIncident(this._repository);

  final IncidentRepository _repository;

  @override
  Future<Either<Failure, Incident>> call(LoadIncidentParams params) {
    return _repository.loadById(
      scope: params.scope,
      incidentId: params.incidentId,
    );
  }
}
