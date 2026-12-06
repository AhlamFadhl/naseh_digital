import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';

abstract class EvaluationRepository {
  Future<Result<List<EvaluationQuestion>>> fetchQuestions();

  Future<Result<List<EvaluationGroupResult>>> fetchGroupResults(int userId);

  /// Sends all [answers] (question id -> answer) and the [total] score.
  Future<Result<void>> submit({
    required int userId,
    required Map<int, int?> answers,
    required double total,
  });
}

/// Local storage of unfinished answers so the user can resume later.
abstract class EvaluationDraftStore {
  Map<int, int?> readAnswers();

  Future<void> saveAnswer(int questionId, int? answer);

  Future<void> clear();
}
