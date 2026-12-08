import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';

enum EvaluationLoadStatus { initial, loading, ready, failure }

enum ResultsStatus { idle, loading, loaded, failure }

enum EvaluationEventKind {
  openQuestion,
  openGroupFinish,
  openResult,
  openConsultation,
  groupSubmitted,
  groupIncomplete,
  submitFailed,
}

/// A one-shot instruction for the UI. [id] makes repeats distinct.
class EvaluationEvent extends Equatable {
  const EvaluationEvent({
    required this.id,
    required this.kind,
    this.groupId = 0,
    this.groupName = '',
    this.category,
  });

  final int id;
  final EvaluationEventKind kind;
  final int groupId;
  final String groupName;
  final Category? category;

  @override
  List<Object?> get props => [id, kind, groupId, groupName, category];
}

class EvaluationState extends Equatable {
  const EvaluationState({
    this.loadStatus = EvaluationLoadStatus.initial,
    this.questions = const [],
    this.index = 0,
    this.isSubmitting = false,
    this.uploadedGroups = const {},
    this.uploadingGroupIds = const {},
    this.resultsStatus = ResultsStatus.idle,
    this.groupResults = const [],
    this.pendingCategory,
    this.pendingGroupId,
    this.failure,
    this.event,
  });

  final EvaluationLoadStatus loadStatus;
  final List<EvaluationQuestion> questions;
  final int index;
  final bool isSubmitting;
  final Map<int, Map<int, int?>> uploadedGroups;
  final Set<int> uploadingGroupIds;
  final ResultsStatus resultsStatus;
  final List<EvaluationGroupResult> groupResults;
  final Category? pendingCategory;
  final int? pendingGroupId;
  final AppFailure? failure;
  final EvaluationEvent? event;

  bool get hasQuestions => questions.isNotEmpty;
  bool get isLastQuestion => index == questions.length - 1;
  bool get isFirstQuestion => index == 0;

  EvaluationQuestion? get current =>
      index >= 0 && index < questions.length ? questions[index] : null;

  List<EvaluationGroupProgress> get groupsProgress =>
      EvaluationScoring.groupsProgress(
        questions,
        uploadedGroups: uploadedGroups,
      );

  bool isGroupUploading(int groupId) => uploadingGroupIds.contains(groupId);

  bool isGroupUploaded(int groupId) => uploadedGroups.containsKey(groupId);

  bool isGroupComplete(int groupId) {
    final groupQuestions =
        questions.where((q) => q.groupId == groupId).toList();
    return groupQuestions.isNotEmpty &&
        groupQuestions.every((q) => q.isAnswered);
  }

  int unansweredCountInGroup(int groupId) =>
      questions.where((q) => q.groupId == groupId && !q.isAnswered).length;

  String? groupNameFor(int groupId) {
    for (final q in questions) {
      if (q.groupId == groupId) return q.groupName;
    }
    return null;
  }

  GroupUploadStatus groupUploadStatus(int groupId) {
    final groupQuestions =
        questions.where((q) => q.groupId == groupId).toList();
    if (groupQuestions.isEmpty) return GroupUploadStatus.notUploaded;
    return EvaluationScoring.groupUploadStatus(
      groupQuestions,
      uploadedGroups[groupId],
    );
  }

  int get answeredCount => questions.where((q) => q.isAnswered).length;

  /// `event` is cleared unless passed again, so each is delivered once.
  EvaluationState copyWith({
    EvaluationLoadStatus? loadStatus,
    List<EvaluationQuestion>? questions,
    int? index,
    bool? isSubmitting,
    Map<int, Map<int, int?>>? uploadedGroups,
    Set<int>? uploadingGroupIds,
    ResultsStatus? resultsStatus,
    List<EvaluationGroupResult>? groupResults,
    Category? pendingCategory,
    bool clearPendingCategory = false,
    int? pendingGroupId,
    bool clearPendingGroupId = false,
    AppFailure? failure,
    EvaluationEvent? event,
  }) {
    return EvaluationState(
      loadStatus: loadStatus ?? this.loadStatus,
      questions: questions ?? this.questions,
      index: index ?? this.index,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      uploadedGroups: uploadedGroups ?? this.uploadedGroups,
      uploadingGroupIds: uploadingGroupIds ?? this.uploadingGroupIds,
      resultsStatus: resultsStatus ?? this.resultsStatus,
      groupResults: groupResults ?? this.groupResults,
      pendingCategory:
          clearPendingCategory ? null : (pendingCategory ?? this.pendingCategory),
      pendingGroupId:
          clearPendingGroupId ? null : (pendingGroupId ?? this.pendingGroupId),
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
        uploadedGroups,
        uploadingGroupIds,
        resultsStatus,
        groupResults,
        pendingCategory,
        pendingGroupId,
        failure,
        event,
      ];
}
