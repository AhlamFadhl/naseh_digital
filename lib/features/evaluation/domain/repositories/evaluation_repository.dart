import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';

abstract class EvaluationRepository {
  Future<Result<List<EvaluationQuestion>>> fetchQuestions();

  Future<Result<List<EvaluationGroupResult>>> fetchGroupResults(int userId);

  /// Sends [answers] (question id -> answer) and the [total] score.
  Future<Result<void>> submit({
    required int userId,
    required Map<int, int?> answers,
    required double total,
    bool isUpdate = false,
  });
}

/// Local storage of unfinished answers and uploaded group snapshots.
abstract class EvaluationDraftStore {
  Map<int, int?> readAnswers();

  Future<void> saveAnswer(int questionId, int? answer);

  /// Returns `groupId -> {questionId: answer}` for groups already uploaded.
  Map<int, Map<int, int?>> readUploadedGroups();

  /// Persists the uploaded answers snapshot for [groupId].
  Future<void> markGroupUploaded(int groupId, Map<int, int?> answers);

  Future<void> clear();
}
