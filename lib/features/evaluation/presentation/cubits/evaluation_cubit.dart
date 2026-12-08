import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/get_evaluation_results_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/load_evaluation_questions_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/save_draft_answer_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/submit_evaluation_usecase.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_state.dart';

/// Drives the whole evaluation flow. It never navigates: it emits
/// [EvaluationEvent]s that the pages turn into navigation.
class EvaluationCubit extends Cubit<EvaluationState> {
  EvaluationCubit({
    required LoadEvaluationQuestionsUseCase loadQuestions,
    required SaveDraftAnswerUseCase saveDraft,
    required SubmitEvaluationUseCase submitEvaluation,
    required GetEvaluationResultsUseCase getResults,
  })  : _loadQuestions = loadQuestions,
        _saveDraft = saveDraft,
        _submitEvaluation = submitEvaluation,
        _getResults = getResults,
        super(const EvaluationState());

  final LoadEvaluationQuestionsUseCase _loadQuestions;
  final SaveDraftAnswerUseCase _saveDraft;
  final SubmitEvaluationUseCase _submitEvaluation;
  final GetEvaluationResultsUseCase _getResults;
  int _eventSeq = 0;

  /// Loads the questions once (and again after a failure).
  /// When [targetGroupId] (or `state.pendingGroupId`) is provided, positions
  /// the current index at that group's first unanswered question.
  Future<void> ensureLoaded({int? targetGroupId}) async {
    final desiredGroup = targetGroupId ?? state.pendingGroupId;
    final status = state.loadStatus;
    if (status == EvaluationLoadStatus.ready) {
      if (desiredGroup != null) {
        goToGroup(desiredGroup);
        emit(state.copyWith(clearPendingGroupId: true));
      }
      return;
    }
    if (status == EvaluationLoadStatus.loading) {
      if (targetGroupId != null && targetGroupId != state.pendingGroupId) {
        emit(state.copyWith(pendingGroupId: targetGroupId));
      }
      return;
    }
    emit(state.copyWith(
      loadStatus: EvaluationLoadStatus.loading,
      pendingGroupId: desiredGroup,
    ));
    final result = await _loadQuestions();
    emit(result.fold(
      onSuccess: (list) {
        final groupToOpen = targetGroupId ?? state.pendingGroupId;
        final initialIndex = groupToOpen == null
            ? 0
            : _firstIndexOfGroupIn(list, groupToOpen);
        return state.copyWith(
          loadStatus: EvaluationLoadStatus.ready,
          questions: list,
          index: initialIndex == -1 ? 0 : initialIndex,
          uploadedGroups: _loadQuestions.readUploadedGroups(),
          clearPendingGroupId: true,
        );
      },
      onFailure: (f) => state.copyWith(
        loadStatus: EvaluationLoadStatus.failure,
        failure: f,
      ),
    ));
  }

  /// Prepares the evaluation flow for [category]'s required evaluation group.
  Future<void> openGroupForCategory(Category category) async {
    final groupId = category.groupId;
    emit(state.copyWith(
      pendingCategory: category,
      pendingGroupId: groupId,
    ));
    if (state.loadStatus == EvaluationLoadStatus.ready) {
      if (groupId != null) goToGroup(groupId);
      emit(state.copyWith(clearPendingGroupId: true));
      return;
    }
    await ensureLoaded(targetGroupId: groupId);
  }

  /// Clears any pending category-targeted evaluation context.
  void clearPendingCategory() {
    if (state.pendingCategory == null && state.pendingGroupId == null) return;
    emit(state.copyWith(
      clearPendingCategory: true,
      clearPendingGroupId: true,
    ));
  }

  /// Returns `true` when the user may start asking in [category].
  /// When [category] is linked to an evaluation group, that specific group
  /// must be uploaded; unlinked categories fall back to [isFullyEvaluated].
  bool isCategoryUnlocked(
    Category category, {
    required bool isFullyEvaluated,
  }) {
    final groupId = category.groupId;
    if (groupId == null) return isFullyEvaluated;
    if (state.isGroupUploaded(groupId)) return true;
    return _loadQuestions.readUploadedGroups().containsKey(groupId);
  }

  void selectAnswer(int? answer) {
    final current = state.current;
    if (current == null) return;
    final updated = [...state.questions]..[state.index] = current.withAnswer(answer);
    emit(state.copyWith(questions: updated));
  }

  /// Saves the current answer if one was chosen, then moves on or ends the
  /// group. Unanswered questions remain unanswered.
  Future<void> next() async {
    final current = state.current;
    if (current == null) return;
    if (current.isAnswered) {
      await _saveDraft(questionId: current.id, answer: current.answer);
    }
    if (current.number == EvaluationScoring.questionsPerGroup) {
      emit(state.copyWith(event: _groupFinished(current)));
    } else {
      emit(state.copyWith(index: state.index + 1));
    }
  }

  /// Moves to the first unanswered question of [groupId] (or its first
  /// question when the whole group is answered). Returns `false` when the
  /// group has no questions.
  bool goToGroup(int groupId) {
    final target = _firstIndexOfGroup(groupId);
    if (target == -1) return false;
    emit(state.copyWith(index: target));
    return true;
  }

  int _firstIndexOfGroup(int groupId) =>
      _firstIndexOfGroupIn(state.questions, groupId);

  int _firstIndexOfGroupIn(List<EvaluationQuestion> questions, int groupId) {
    final unanswered = questions.indexWhere(
      (q) => q.groupId == groupId && !q.isAnswered,
    );
    if (unanswered != -1) return unanswered;
    return questions.indexWhere((q) => q.groupId == groupId);
  }

  void previous() {
    if (state.isFirstQuestion) return;
    emit(state.copyWith(index: state.index - 1));
  }

  /// "Previous" pressed on the group-finished screen.
  void previousFromFinish() {
    if (state.isFirstQuestion) return;
    emit(state.copyWith(
      index: state.index - 1,
      event: _event(EvaluationEventKind.openQuestion),
    ));
  }

  /// Jumps to the first unanswered question of [groupId] and opens it.
  void resumeIncompleteGroup(int groupId) {
    if (!goToGroup(groupId)) return;
    emit(state.copyWith(event: _event(EvaluationEventKind.openQuestion)));
  }

  /// Uploads (or re-uploads after editing) a single group's answers without
  /// waiting for the rest of the evaluation to finish.
  /// Requires every question in [groupId] to be answered first.
  Future<bool> submitGroup(
    int groupId, {
    bool emitSuccessEvent = true,
  }) async {
    if (state.isGroupUploading(groupId)) return false;
    if (!state.isGroupComplete(groupId)) {
      emit(state.copyWith(
        event: _event(EvaluationEventKind.groupIncomplete, groupId: groupId),
      ));
      return false;
    }
    final isUpdate = state.uploadedGroups.containsKey(groupId);
    final uploading = {...state.uploadingGroupIds, groupId};
    emit(state.copyWith(
      isSubmitting: true,
      uploadingGroupIds: uploading,
    ));

    final result = await _submitEvaluation.submitGroup(
      groupId: groupId,
      allQuestions: state.questions,
      isUpdate: isUpdate,
    );

    final remainingUploading = {...state.uploadingGroupIds}..remove(groupId);
    return result.fold(
      onSuccess: (snapshot) {
        final nextUploaded = {...state.uploadedGroups, groupId: snapshot};
        emit(state.copyWith(
          isSubmitting: remainingUploading.isNotEmpty,
          uploadingGroupIds: remainingUploading,
          uploadedGroups: nextUploaded,
          event: emitSuccessEvent
              ? _event(EvaluationEventKind.groupSubmitted, groupId: groupId)
              : null,
        ));
        return true;
      },
      onFailure: (f) {
        emit(state.copyWith(
          isSubmitting: remainingUploading.isNotEmpty,
          uploadingGroupIds: remainingUploading,
          failure: f,
          event: _event(EvaluationEventKind.submitFailed, groupId: groupId),
        ));
        return false;
      },
    );
  }

  /// "Continue" / "Result" pressed on the group-finished screen.
  /// Uploads the finished group first if it has not been saved or was edited.
  Future<void> continueFromFinish() async {
    if (state.isSubmitting) return;
    final current = state.current;
    if (current != null &&
        state.groupUploadStatus(current.groupId) !=
            GroupUploadStatus.uploaded) {
      final ok = await submitGroup(current.groupId, emitSuccessEvent: false);
      if (!ok) return;
    }

    if (!state.isLastQuestion) {
      emit(state.copyWith(
        index: state.index + 1,
        event: _event(EvaluationEventKind.openQuestion),
      ));
      return;
    }
    emit(state.copyWith(event: _event(EvaluationEventKind.openResult)));
  }

  /// Uploads the pending category's required group (if not yet uploaded) and
  /// emits [EvaluationEventKind.openConsultation] to jump straight to asking.
  Future<void> continueToPendingCategory() async {
    if (state.isSubmitting) return;
    final category = state.pendingCategory;
    if (category == null) {
      await continueFromFinish();
      return;
    }
    final targetGroupId = category.groupId ?? state.current?.groupId;
    if (targetGroupId != null &&
        state.groupUploadStatus(targetGroupId) != GroupUploadStatus.uploaded) {
      final ok = await submitGroup(targetGroupId, emitSuccessEvent: false);
      if (!ok) return;
    }
    emit(state.copyWith(
      clearPendingCategory: true,
      clearPendingGroupId: true,
      event: _event(
        EvaluationEventKind.openConsultation,
        groupId: targetGroupId ?? 0,
        category: category,
      ),
    ));
  }

  Future<void> loadResults() async {
    emit(state.copyWith(resultsStatus: ResultsStatus.loading));
    final result = await _getResults();
    emit(result.fold(
      onSuccess: (groups) => state.copyWith(
        resultsStatus: ResultsStatus.loaded,
        groupResults: groups,
      ),
      onFailure: (f) => state.copyWith(
        resultsStatus: ResultsStatus.failure,
        failure: f,
      ),
    ));
  }

  EvaluationEvent _groupFinished(EvaluationQuestion question) {
    return _event(
      EvaluationEventKind.openGroupFinish,
      groupId: question.groupId,
      groupName: question.groupName,
    );
  }

  EvaluationEvent _event(
    EvaluationEventKind kind, {
    int groupId = 0,
    String groupName = '',
    Category? category,
  }) {
    return EvaluationEvent(
      id: ++_eventSeq,
      kind: kind,
      groupId: groupId,
      groupName: groupName,
      category: category,
    );
  }
}
