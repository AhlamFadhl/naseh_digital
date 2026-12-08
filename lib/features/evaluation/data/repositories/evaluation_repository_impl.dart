import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/api_response.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/core/result/repository_guard.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';

class EvaluationRepositoryImpl
    with RepositoryGuard
    implements EvaluationRepository {
  EvaluationRepositoryImpl(
    this._client, {
    this.failureMapper = const FailureMapper(),
  });

  final ApiClient _client;
  @override
  final FailureMapper failureMapper;

  @override
  Future<Result<List<EvaluationQuestion>>> fetchQuestions() {
    return guard(() async {
      final data = await _client.get(ApiEndpoints.evaluations);
      return ensureJsonList(data).map(_questionFromJson).toList();
    });
  }

  @override
  Future<Result<List<EvaluationGroupResult>>> fetchGroupResults(int userId) {
    return guard(() async {
      final data = await _client.post(
        ApiEndpoints.evaluationResults,
        data: {'usr_id': userId},
      );
      return ensureJsonList(data).map(_groupFromJson).toList();
    });
  }

  @override
  Future<Result<void>> submit({
    required int userId,
    required Map<int, int?> answers,
    required double total,
    bool isUpdate = false,
  }) {
    return guardVoid(() async {
      final now = DateTime.now().toString();
      final data = await _client.post(
        ApiEndpoints.newEvaluationResult,
        data: {
          'data': [
            for (final entry in answers.entries)
              {
                'id': 0,
                'usr_id': userId,
                'eva_id': entry.key,
                'eva_result': entry.value,
                'created_at': now,
                'update_at': isUpdate ? now : null,
              },
          ],
          'result': total,
        },
      );
      _ensureAccepted(data);
    });
  }

  /// The backend answers `status` 1 (saved) or -1 (already saved).
  void _ensureAccepted(dynamic data) {
    final status = data is Map ? data['status'] : null;
    if (status == 1 || status == -1) return;
    throw const ServerException('حدث خطأ اثناء حفظ التقييم!');
  }

  EvaluationQuestion _questionFromJson(Map<String, dynamic> json) {
    return EvaluationQuestion(
      id: json['id'] as int,
      number: json['no'] as int,
      title: (json['title'] as String?) ?? '',
      groupId: json['grp_id'] as int,
      groupName: (json['name'] as String?) ?? '',
      answer: json['result'] as int?,
    );
  }

  EvaluationGroupResult _groupFromJson(Map<String, dynamic> json) {
    return EvaluationGroupResult(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? '',
      score: int.tryParse('${json['result']}') ?? 0,
    );
  }
}
