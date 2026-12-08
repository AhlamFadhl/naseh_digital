import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';

/// Pure score math for the project evaluation.
abstract final class EvaluationScoring {
  /// Number of questions in each group.
  static const int questionsPerGroup = 10;

  /// Total number of groups.
  static const int groupCount = 15;

  static int groupScore(List<EvaluationQuestion> all, int groupId) {
    return all
        .where((q) => q.groupId == groupId)
        .fold(0, (sum, q) => sum + (q.answer ?? 0));
  }

  static double totalScore(List<EvaluationQuestion> all) {
    return all.fold<int>(0, (sum, q) => sum + (q.answer ?? 0)).toDouble();
  }

  static int remainingGroups(int currentGroupId) =>
      groupCount - currentGroupId;

  /// Answered / total questions and upload status for every group, in order.
  static List<EvaluationGroupProgress> groupsProgress(
    List<EvaluationQuestion> all, {
    Map<int, Map<int, int?>> uploadedGroups = const {},
  }) {
    final groups = <int, List<EvaluationQuestion>>{};
    for (final q in all) {
      groups.putIfAbsent(q.groupId, () => []).add(q);
    }
    return [
      for (final entry in groups.entries)
        EvaluationGroupProgress(
          groupId: entry.key,
          groupName: entry.value.first.groupName,
          answeredCount: entry.value.where((q) => q.isAnswered).length,
          totalCount: entry.value.length,
          uploadStatus: groupUploadStatus(
            entry.value,
            uploadedGroups[entry.key],
          ),
        ),
    ];
  }

  /// Computes whether [groupQuestions] are not uploaded, synced, or modified.
  static GroupUploadStatus groupUploadStatus(
    List<EvaluationQuestion> groupQuestions,
    Map<int, int?>? uploadedSnapshot,
  ) {
    if (uploadedSnapshot == null) return GroupUploadStatus.notUploaded;
    for (final q in groupQuestions) {
      if (!uploadedSnapshot.containsKey(q.id) ||
          uploadedSnapshot[q.id] != q.answer) {
        return GroupUploadStatus.modified;
      }
    }
    return GroupUploadStatus.uploaded;
  }
}
