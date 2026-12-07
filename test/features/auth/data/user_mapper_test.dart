import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/features/auth/data/mappers/user_mapper.dart';
import 'package:naseh_digital/features/auth/data/models/user_dto.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';

const _json = <String, dynamic>{
  'usr_id': 7,
  'usr_name': 'Ali',
  'usr_phone': '777',
  'usr_email': 'ali@mail.com',
  'usr_type': 1,
  'usr_stop': 1,
  'usr_result': '3.5',
  'count_question': 4,
  'prj_name': 'Shop',
  'prj_woner': 'Ali',
  'prj_idea': 'Idea',
  'prj_city': 1,
  'prj_drct': 2,
  'prj_location': 3,
  'prj_age': 4,
  'prj_type': 5,
  'provider': 'google',
};

void main() {
  test('UserDto + toEntity map backend keys', () {
    final user = UserMapper.toEntity(UserDto.fromJson(_json));
    expect(user.id, 7);
    expect(user.name, 'Ali');
    expect(user.isSuspended, isTrue);
    expect(user.evaluationResult, 3.5);
    expect(user.hasCompletedEvaluation, isTrue);
    expect(user.provider, 'google');
    expect(user.project.ownerName, 'Ali');
    expect(user.project.typeId, 5);
  });

  test('missing optional fields use defaults', () {
    final dto = UserDto.fromJson({
      'usr_id': 1,
      'usr_name': 'n',
      'usr_email': 'e@e.com',
      'usr_type': 0,
      'usr_stop': 0,
      'usr_result': null,
    });
    final user = UserMapper.toEntity(dto);
    expect(user.provider, 'platform');
    expect(user.evaluationResult, isNull);
    expect(user.isSuspended, isFalse);
    expect(user.phone, '');
  });

  test('toRegisterRequest builds the backend payload', () {
    const params = RegisterParams(
      email: 'a@a.com',
      username: 'u',
      password: 'p',
      project: ProjectInfo(name: 'P', ownerName: 'O', cityId: 1, typeId: 2),
    );
    final map = UserMapper.toRegisterRequest(
      params,
      pushToken: 'tok',
      appVersion: '1.4.3',
    );
    expect(map['usr_id'], 0);
    expect(map['usr_email'], 'a@a.com');
    expect(map['prj_woner'], 'O');
    expect(map['prj_type'], 2);
    expect(map['fb_token'], 'tok');
    expect(map['ver_no'], '1.4.4');
  });

  test('toLoginRequest builds the backend payload', () {
    final map = UserMapper.toLoginRequest(
      const LoginCredentials(email: 'a@a.com', password: 'p'),
      pushToken: 't',
      deviceId: 'd',
      appVersion: 'v',
    );
    expect(map['usr_email'], 'a@a.com');
    expect(map['provider'], 'platform');
    expect(map['device_id'], 'd');
  });
}
