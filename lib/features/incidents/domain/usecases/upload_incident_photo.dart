// MBGTrack — UploadIncidentPhoto use case.

import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_photo.dart';
import 'package:mbgtrack/features/incidents/domain/entities/incident_scope.dart';
import 'package:mbgtrack/features/incidents/domain/repositories/incident_repository.dart';

class UploadIncidentPhotoParams {
  const UploadIncidentPhotoParams({
    required this.scope,
    required this.session,
    required this.incidentId,
    required this.photoBytes,
    this.mimeType,
  });
  final IncidentScope scope;
  final AuthSession session;
  final String incidentId;
  final List<int> photoBytes;
  final String? mimeType;
}

class UploadIncidentPhoto
    implements
        UseCase<Either<Failure, IncidentPhoto>, UploadIncidentPhotoParams> {
  const UploadIncidentPhoto(this._repository);

  final IncidentRepository _repository;

  @override
  Future<Either<Failure, IncidentPhoto>> call(
    UploadIncidentPhotoParams params,
  ) {
    return _repository.uploadPhoto(
      scope: params.scope,
      session: params.session,
      incidentId: params.incidentId,
      photoBytes: params.photoBytes,
      mimeType: params.mimeType,
    );
  }
}
