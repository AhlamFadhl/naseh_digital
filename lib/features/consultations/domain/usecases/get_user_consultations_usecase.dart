import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

class GetUserConsultationsUseCase {
  GetUserConsultationsUseCase(this._repository, this._session);

  final ConsultationRepository _repository;
  final SessionManager _session;

  Future<Result<List<Consultation>>> call() {
    final userId = _session.currentUserId;
    if (userId == null) {
      return Future.value(const FailureResult(UnauthorizedFailure()));
    }
    return _repository.getUserConsultations(userId);
  }
}
