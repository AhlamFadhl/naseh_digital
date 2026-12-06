import 'package:naseh_digital/features/auth/data/models/user_dto.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

/// Converts between DTOs, domain entities and request payloads.
abstract final class UserMapper {
  static User toEntity(UserDto dto) {
    return User(
      id: dto.id,
      name: dto.name,
      email: dto.email,
      phone: dto.phone ?? '',
      type: dto.type,
      isSuspended: dto.stop == 1,
      provider: dto.provider,
      evaluationResult: dto.result,
      questionCount: dto.questionCount,
      project: _toProjectInfo(dto),
    );
  }

  static ProjectInfo _toProjectInfo(UserDto dto) {
    return ProjectInfo(
      ownerName: dto.projectOwner,
      name: dto.projectName,
      idea: dto.projectIdea,
      cityId: dto.projectCity,
      directorateId: dto.projectDirectorate,
      locationId: dto.projectLocation,
      ageId: dto.projectAge,
      typeId: dto.projectType,
    );
  }

  static Map<String, dynamic> toLoginRequest(
    LoginCredentials credentials, {
    required String pushToken,
    required String? deviceId,
    required String appVersion,
  }) {
    return {
      'usr_email': credentials.email,
      'usr_pass': credentials.password,
      'fb_token': pushToken,
      'device_id': deviceId,
      'provider': credentials.provider,
      'ver_no': appVersion,
    };
  }

  static Map<String, dynamic> toRegisterRequest(
    RegisterParams params, {
    required String pushToken,
    required String appVersion,
  }) {
    final project = params.project;
    return {
      'usr_id': 0,
      'usr_name': params.username,
      'usr_phone': '',
      'usr_email': params.email,
      'usr_pass': params.password,
      'usr_type': 0,
      'usr_stop': 0,
      'usr_result': null,
      'prj_name': project.name,
      'prj_woner': project.ownerName,
      'prj_idea': project.idea,
      'prj_city': project.cityId,
      'prj_drct': project.directorateId,
      'prj_location': project.locationId,
      'prj_age': project.ageId,
      'prj_type': project.typeId,
      'provider': params.provider,
      'fb_token': pushToken,
      'device_id': '',
      'ver_no': appVersion,
    };
  }
}
