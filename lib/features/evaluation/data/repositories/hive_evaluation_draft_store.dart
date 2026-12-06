import 'package:hive/hive.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';

/// Keeps unfinished answers in a Hive box. The entry layout
/// (`evaluation<id>` -> map with `id` and `result`) matches older versions.
class HiveEvaluationDraftStore implements EvaluationDraftStore {
  HiveEvaluationDraftStore(this._box);

  final Box<dynamic> _box;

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
  Future<void> clear() async {
    await _box.clear();
  }
}
