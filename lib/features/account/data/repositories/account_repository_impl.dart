import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/api_response.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/core/result/repository_guard.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/account/domain/repositories/account_repository.dart';
import 'package:naseh_digital/features/auth/data/mappers/user_mapper.dart';
import 'package:naseh_digital/features/auth/data/models/user_dto.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

class AccountRepositoryImpl with RepositoryGuard implements AccountRepository {
  AccountRepositoryImpl(
    this._client, {
    this.failureMapper = const FailureMapper(),
  });

  final ApiClient _client;
  @override
  final FailureMapper failureMapper;

  @override
  Future<Result<User>> updatePersonalData({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String dialCode,
  }) {
    return guard(() async {
      final data = await _client.post(
        ApiEndpoints.updateUser,
        data: {
          'usr_name': name,
          'usr_email': email,
          'usr_phone': phone,
          'usr_key': dialCode,
          'usr_id': userId,
        },
      );
      return _parseUser(ensureApiSuccess(data));
    });
  }

  @override
  Future<Result<User>> updateProject({
    required int userId,
    required ProjectInfo project,
  }) {
    return guard(() async {
      final data = await _client.post(
        ApiEndpoints.updateProject,
        data: {
          'prj_name': project.name,
          'prj_woner': project.ownerName,
          'prj_idea': project.idea,
          'prj_city': project.cityId,
          'prj_drct': project.directorateId,
          'prj_location': project.locationId,
          'prj_age': project.ageId,
          'prj_type': project.typeId,
          'usr_id': userId,
        },
      );
      return _parseUser(ensureApiSuccess(data));
    });
  }

  @override
  Future<Result<void>> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) {
    return guardVoid(() async {
      final data = await _client.post(
        ApiEndpoints.changePassword,
        data: {
          'oldPass': oldPassword,
          'newPass': newPassword,
          'usr_id': userId,
        },
      );
      ensureApiSuccess(data);
    });
  }

  User _parseUser(Map<String, dynamic> response) {
    final user = response['user'];
    if (user is! Map<String, dynamic>) {
      throw const ParseException('Missing user payload');
    }
    return UserMapper.toEntity(UserDto.fromJson(user));
  }
}
