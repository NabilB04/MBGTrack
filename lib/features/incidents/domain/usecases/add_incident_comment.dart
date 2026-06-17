// MBGTrack — AddIncidentComment use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/repositories/incident_repository.dart';

class AddIncidentCommentParams {
  const AddIncidentCommentParams({
    required this.scope,
    required this.session,
    required this.incidentId,
    required this.note,
  });
  final IncidentScope scope;
  final AuthSession session;
  final String incidentId;
  final String note;
}

class AddIncidentComment
    implements
        UseCase<Either<Failure, Incident>, AddIncidentCommentParams> {
  const AddIncidentComment(this._repository);

  final IncidentRepository _repository;

  @override
  Future<Either<Failure, Incident>> call(AddIncidentCommentParams params) {
    return _repository.addComment(
      scope: params.scope,
      session: params.session,
      incidentId: params.incidentId,
      note: params.note,
    );
  }
}
