// MBGTrack — WatchIncidentList use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/repositories/incident_repository.dart';

class WatchIncidentListParams {
  const WatchIncidentListParams({required this.scope, this.filter});
  final IncidentScope scope;
  final IncidentListFilter? filter;
}

class WatchIncidentList {
  const WatchIncidentList(this._repository);

  final IncidentRepository _repository;

  Stream<Either<Failure, List<Incident>>> call(
    WatchIncidentListParams params,
  ) {
    return _repository.watchList(
      scope: params.scope,
      filter: params.filter ?? const IncidentListFilter(),
    );
  }
}
