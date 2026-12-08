import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';

/// Loads the questions and restores answers saved in a previous session.
class LoadEvaluationQuestionsUseCase {
  LoadEvaluationQuestionsUseCase(this._repository, this._drafts);

  final EvaluationRepository _repository;
  final EvaluationDraftStore _drafts;

  Future<Result<List<EvaluationQuestion>>> call() async {
    final result = await _repository.fetchQuestions();
    return switch (result) {
      Success(:final data) => Success(_applyDrafts(data)),
      FailureResult() => result,
    };
  }

  /// Reads the persisted per-group uploaded answer snapshots.
  Map<int, Map<int, int?>> readUploadedGroups() => _drafts.readUploadedGroups();

  List<EvaluationQuestion> _applyDrafts(List<EvaluationQuestion> questions) {
    final drafts = _drafts.readAnswers();
    return [
      for (final q in questions)
        q.answer == null && drafts.containsKey(q.id)
            ? q.withAnswer(drafts[q.id])
            : q,
    ];
  }
}
