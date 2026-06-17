// MBGTrack — CreateIncident use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_draft.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/repositories/incident_repository.dart';

class CreateIncidentParams {
  const CreateIncidentParams({
    required this.scope,
    required this.session,
    required this.draft,
  });
  final IncidentScope scope;
  final AuthSession session;
  final IncidentDraft draft;
}

class CreateIncident
    implements UseCase<Either<Failure, Incident>, CreateIncidentParams> {
  const CreateIncident(this._repository);

  final IncidentRepository _repository;

  @override
  Future<Either<Failure, Incident>> call(CreateIncidentParams params) {
    return _repository.createIncident(
      scope: params.scope,
      session: params.session,
      draft: params.draft,
    );
  }
}
