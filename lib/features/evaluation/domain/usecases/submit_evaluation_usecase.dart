import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';

/// Submits all answers; on success clears drafts and stores the score.
class SubmitEvaluationUseCase {
  SubmitEvaluationUseCase(this._repository, this._drafts, this._session);

  final EvaluationRepository _repository;
  final EvaluationDraftStore _drafts;
  final SessionManager _session;

  Future<Result<double>> call(List<EvaluationQuestion> questions) async {
    final userId = _session.currentUserId;
    if (userId == null) return const FailureResult(UnauthorizedFailure());
    final total = EvaluationScoring.totalScore(questions);
    final result = await _repository.submit(
      userId: userId,
      answers: {for (final q in questions) q.id: q.answer},
      total: total,
    );
    return switch (result) {
      Success() => _onSubmitted(total),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }

  Future<Result<double>> _onSubmitted(double total) async {
    await _drafts.clear();
    final user = _session.currentUser;
    if (user != null) {
      await _session.updateCachedUser(user.copyWith(evaluationResult: total));
    }
    return Success(total);
  }
}
