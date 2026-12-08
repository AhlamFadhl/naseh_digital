import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';

/// Submits evaluation answers (either a single group or the whole evaluation).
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

  /// Uploads only [groupId]'s answers without waiting for the rest of the
  /// evaluation. Preserves drafts so the user can still edit and re-upload.
  /// Updates the cached user's `evaluationResult` once every group is uploaded.
  Future<Result<Map<int, int?>>> submitGroup({
    required int groupId,
    required List<EvaluationQuestion> allQuestions,
    bool isUpdate = false,
  }) async {
    final userId = _session.currentUserId;
    if (userId == null) return const FailureResult(UnauthorizedFailure());

    final groupQuestions =
        allQuestions.where((q) => q.groupId == groupId).toList();
    if (groupQuestions.isEmpty) {
      return const Success({});
    }

    for (final q in groupQuestions) {
      if (q.isAnswered) {
        await _drafts.saveAnswer(q.id, q.answer);
      }
    }

    final groupAnswers = {for (final q in groupQuestions) q.id: q.answer};
    final total = EvaluationScoring.totalScore(allQuestions);
    final result = await _repository.submit(
      userId: userId,
      answers: groupAnswers,
      total: total,
      isUpdate: isUpdate,
    );

    return switch (result) {
      Success() => _onGroupSubmitted(
          groupId: groupId,
          groupAnswers: groupAnswers,
          allQuestions: allQuestions,
          total: total,
        ),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }

  Future<Result<Map<int, int?>>> _onGroupSubmitted({
    required int groupId,
    required Map<int, int?> groupAnswers,
    required List<EvaluationQuestion> allQuestions,
    required double total,
  }) async {
    await _drafts.markGroupUploaded(groupId, groupAnswers);
    final uploadedIds = {..._drafts.readUploadedGroups().keys, groupId};
    final allGroupIds = {for (final q in allQuestions) q.groupId};
    if (allGroupIds.isNotEmpty && allGroupIds.every(uploadedIds.contains)) {
      final user = _session.currentUser;
      if (user != null) {
        await _session.updateCachedUser(user.copyWith(evaluationResult: total));
      }
    }
    return Success(groupAnswers);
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
