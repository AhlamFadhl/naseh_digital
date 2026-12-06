import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';

class GetEvaluationResultsUseCase {
  GetEvaluationResultsUseCase(this._repository, this._session);

  final EvaluationRepository _repository;
  final SessionManager _session;

  Future<Result<List<EvaluationGroupResult>>> call() {
    final userId = _session.currentUserId;
    if (userId == null) {
      return Future.value(const FailureResult(UnauthorizedFailure()));
    }
    return _repository.fetchGroupResults(userId);
  }
}
