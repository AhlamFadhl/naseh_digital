import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';

enum EvaluationLoadStatus { initial, loading, ready, failure }

enum ResultsStatus { idle, loading, loaded, failure }

enum EvaluationEventKind {
  openQuestion,
  openGroupFinish,
  openResult,
  submitFailed,
}

/// A one-shot instruction for the UI. [id] makes repeats distinct.
class EvaluationEvent extends Equatable {
  const EvaluationEvent({
    required this.id,
    required this.kind,
    this.groupId = 0,
    this.groupName = '',
  });

  final int id;
  final EvaluationEventKind kind;
  final int groupId;
  final String groupName;

  @override
  List<Object?> get props => [id, kind, groupId, groupName];
}

class EvaluationState extends Equatable {
  const EvaluationState({
    this.loadStatus = EvaluationLoadStatus.initial,
    this.questions = const [],
    this.index = 0,
    this.isSubmitting = false,
    this.resultsStatus = ResultsStatus.idle,
    this.groupResults = const [],
    this.failure,
    this.event,
  });

  final EvaluationLoadStatus loadStatus;
  final List<EvaluationQuestion> questions;
  final int index;
  final bool isSubmitting;
  final ResultsStatus resultsStatus;
  final List<EvaluationGroupResult> groupResults;
  final AppFailure? failure;
  final EvaluationEvent? event;

  bool get hasQuestions => questions.isNotEmpty;
  bool get isLastQuestion => index == questions.length - 1;
  bool get isFirstQuestion => index == 0;

  EvaluationQuestion? get current =>
      index >= 0 && index < questions.length ? questions[index] : null;

  List<EvaluationGroupProgress> get groupsProgress =>
      EvaluationScoring.groupsProgress(questions);

  int get answeredCount => questions.where((q) => q.isAnswered).length;

  /// `event` is cleared unless passed again, so each is delivered once.
  EvaluationState copyWith({
    EvaluationLoadStatus? loadStatus,
    List<EvaluationQuestion>? questions,
    int? index,
    bool? isSubmitting,
    ResultsStatus? resultsStatus,
    List<EvaluationGroupResult>? groupResults,
    AppFailure? failure,
    EvaluationEvent? event,
  }) {
    return EvaluationState(
      loadStatus: loadStatus ?? this.loadStatus,
      questions: questions ?? this.questions,
      index: index ?? this.index,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      resultsStatus: resultsStatus ?? this.resultsStatus,
      groupResults: groupResults ?? this.groupResults,
      failure: failure,
      event: event,
    );
  }

  @override
  List<Object?> get props => [
        loadStatus,
        questions,
        index,
        isSubmitting,
        resultsStatus,
        groupResults,
        failure,
        event,
      ];
}
