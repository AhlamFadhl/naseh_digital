import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/api_response.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/features/auth/data/models/user_dto.dart';

abstract class AuthRemoteDataSource {
  Future<UserDto> login(Map<String, dynamic> payload);

  Future<String?> checkEmail(String email);

  Future<void> verifyEmail({required String email, required String code});

  Future<UserDto> register(Map<String, dynamic> payload);

  Future<void> sendVerificationCode(String email);

  Future<void> checkVerificationCode({
    required String email,
    required String code,
  });

  Future<void> setNewPassword({
    required String email,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<UserDto> login(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.login, data: payload);
    return _parseUser(ensureApiSuccess(data));
  }

  @override
  Future<String?> checkEmail(String email) async {
    final data = await _client.post(
      ApiEndpoints.checkEmail,
      data: {'usr_email': email},
    );
    final body = ensureApiSuccess(data);
    return body['message']?.toString();
  }

  @override
  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    final data = await _client.post(
      ApiEndpoints.verifyEmail,
      data: {'usr_email': email, 'code': code},
    );
    ensureApiSuccess(data);
  }

  @override
  Future<UserDto> register(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.register, data: payload);
    return _parseUser(ensureApiSuccess(data));
  }

  @override
  Future<void> sendVerificationCode(String email) async {
    final data = await _client.post(
      ApiEndpoints.sendVerificationCode,
      data: {'usr_email': email},
    );
    ensureApiSuccess(data);
  }

  @override
  Future<void> checkVerificationCode({
    required String email,
    required String code,
  }) async {
    final data = await _client.post(
      ApiEndpoints.checkVerificationCode,
      data: {'usr_email': email, 'code': code},
    );
    ensureApiSuccess(data);
  }

  @override
  Future<void> setNewPassword({
    required String email,
    required String newPassword,
  }) async {
    final data = await _client.post(
      ApiEndpoints.newPassword,
      data: {'usr_email': email, 'newpass': newPassword},
    );
    ensureApiSuccess(data);
  }

  UserDto _parseUser(Map<String, dynamic> data) {
    final user = data['user'];
    if (user is! Map<String, dynamic>) {
      throw const ParseException('Missing user payload');
    }
    return UserDto.fromJson(user);
  }
}
