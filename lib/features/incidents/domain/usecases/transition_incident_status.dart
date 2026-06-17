// MBGTrack — TransitionIncidentStatus use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_status.dart';
import 'package:mbgtrack/features/incidents/domain/repositories/incident_repository.dart';

class TransitionIncidentStatusParams {
  const TransitionIncidentStatusParams({
    required this.scope,
    required this.session,
    required this.incidentId,
    required this.next,
    this.note,
  });
  final IncidentScope scope;
  final AuthSession session;
  final String incidentId;
  final IncidentStatus next;
  final String? note;
}

class TransitionIncidentStatus
    implements
        UseCase<Either<Failure, Incident>, TransitionIncidentStatusParams> {
  const TransitionIncidentStatus(this._repository);

  final IncidentRepository _repository;

  @override
  Future<Either<Failure, Incident>> call(
    TransitionIncidentStatusParams params,
  ) {
    return _repository.transitionStatus(
      scope: params.scope,
      session: params.session,
      incidentId: params.incidentId,
      next: params.next,
      note: params.note,
    );
  }
}
