import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/api_response.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/core/result/repository_guard.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/more/domain/repositories/contact_repository.dart';

class ContactRepositoryImpl with RepositoryGuard implements ContactRepository {
  ContactRepositoryImpl(
    this._client, {
    this.failureMapper = const FailureMapper(),
  });

  final ApiClient _client;
  @override
  final FailureMapper failureMapper;

  @override
  Future<Result<void>> sendMessage({
    required int userId,
    required String title,
    required String content,
  }) {
    return guardVoid(() async {
      final data = await _client.post(
        ApiEndpoints.newMessage,
        data: {
          'msg_user': userId,
          'msg_title': title,
          'msg_content': content,
        },
      );
      ensureApiSuccess(data);
    });
  }
}
