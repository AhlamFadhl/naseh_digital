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

  /// Answered / total questions for every group, in question order.
  static List<EvaluationGroupProgress> groupsProgress(
    List<EvaluationQuestion> all,
  ) {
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
        ),
    ];
  }
}
