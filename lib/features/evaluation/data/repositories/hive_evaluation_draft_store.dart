import 'package:hive/hive.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';

/// Keeps unfinished answers and uploaded group snapshots in a Hive box.
/// Draft entries (`evaluation<id>` -> map with `id` and `result`) match older
/// versions; uploaded snapshots use `uploaded_group_<groupId>`.
class HiveEvaluationDraftStore implements EvaluationDraftStore {
  HiveEvaluationDraftStore(this._box);

  final Box<dynamic> _box;

  static String _uploadedGroupKey(int groupId) => 'uploaded_group_$groupId';

  @override
  Map<int, int?> readAnswers() {
    final answers = <int, int?>{};
    for (final value in _box.values) {
      if (value is! Map || value['id'] is! int) continue;
      answers[value['id'] as int] = value['result'] as int?;
    }
    return answers;
  }

  @override
  Future<void> saveAnswer(int questionId, int? answer) {
    return _box.put('evaluation$questionId', {
      'id': questionId,
      'result': answer,
    });
  }

  @override
  Map<int, Map<int, int?>> readUploadedGroups() {
    final groups = <int, Map<int, int?>>{};
    for (final value in _box.values) {
      if (value is! Map ||
          value['groupId'] is! int ||
          value['answers'] is! Map) {
        continue;
      }
      final rawAnswers = value['answers'] as Map;
      final parsed = <int, int?>{};
      for (final entry in rawAnswers.entries) {
        final qId = entry.key is int
            ? entry.key as int
            : int.tryParse('${entry.key}');
        if (qId == null) continue;
        parsed[qId] = entry.value as int?;
      }
      groups[value['groupId'] as int] = parsed;
    }
    return groups;
  }

  @override
  Future<void> markGroupUploaded(int groupId, Map<int, int?> answers) {
    return _box.put(_uploadedGroupKey(groupId), {
      'groupId': groupId,
      'answers': {for (final e in answers.entries) '${e.key}': e.value},
    });
  }

  @override
  Future<void> clear() async {
    await _box.clear();
  }
}
