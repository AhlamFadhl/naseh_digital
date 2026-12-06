import 'package:flutter_bloc/flutter_bloc.dart';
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
  Future<void> ensureLoaded() async {
    final status = state.loadStatus;
    if (status == EvaluationLoadStatus.ready ||
        status == EvaluationLoadStatus.loading) {
      return;
    }
    emit(state.copyWith(loadStatus: EvaluationLoadStatus.loading));
    final result = await _loadQuestions();
    emit(result.fold(
      onSuccess: (list) => state.copyWith(
        loadStatus: EvaluationLoadStatus.ready,
        questions: list,
        index: 0,
      ),
      onFailure: (f) => state.copyWith(
        loadStatus: EvaluationLoadStatus.failure,
        failure: f,
      ),
    ));
  }

  void selectAnswer(int? answer) {
    final current = state.current;
    if (current == null) return;
    final updated = [...state.questions]..[state.index] = current.withAnswer(answer);
    emit(state.copyWith(questions: updated));
  }

  /// Saves the current answer (the shown choice counts as answered), then
  /// moves on or ends the group.
  Future<void> next() async {
    final current = state.current;
    if (current == null) return;
    await _saveDraft(questionId: current.id, answer: current.answer);
    final questions = _markCurrentAnswered(current);
    if (current.number == EvaluationScoring.questionsPerGroup) {
      emit(state.copyWith(
        questions: questions,
        event: _groupFinished(current),
      ));
    } else {
      emit(state.copyWith(questions: questions, index: state.index + 1));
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

  int _firstIndexOfGroup(int groupId) {
    final questions = state.questions;
    final unanswered = questions.indexWhere(
      (q) => q.groupId == groupId && !q.isAnswered,
    );
    if (unanswered != -1) return unanswered;
    return questions.indexWhere((q) => q.groupId == groupId);
  }

  List<EvaluationQuestion> _markCurrentAnswered(EvaluationQuestion current) {
    if (current.isAnswered) return state.questions;
    return [...state.questions]..[state.index] =
        current.withAnswer(current.answer);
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

  /// "Continue" / "Result" pressed on the group-finished screen.
  Future<void> continueFromFinish() async {
    if (state.isSubmitting) return;
    if (!state.isLastQuestion) {
      emit(state.copyWith(
        index: state.index + 1,
        event: _event(EvaluationEventKind.openQuestion),
      ));
      return;
    }
    await _submit();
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

  Future<void> _submit() async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _submitEvaluation(state.questions);
    emit(result.fold(
      onSuccess: (_) => state.copyWith(
        isSubmitting: false,
        event: _event(EvaluationEventKind.openResult),
      ),
      onFailure: (f) => state.copyWith(
        isSubmitting: false,
        failure: f,
        event: _event(EvaluationEventKind.submitFailed),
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
  }) {
    return EvaluationEvent(
      id: ++_eventSeq,
      kind: kind,
      groupId: groupId,
      groupName: groupName,
    );
  }
}
