import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/core/result/repository_guard.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/services/device_info_service.dart';
import 'package:naseh_digital/core/services/push_notification_service.dart';
import 'package:naseh_digital/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:naseh_digital/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:naseh_digital/features/auth/data/mappers/user_mapper.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl with RepositoryGuard implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required FirebaseAuthDataSource firebaseAuth,
    required DeviceInfoService deviceInfo,
    required PushNotificationService pushNotifications,
    required AppConfig config,
    this.failureMapper = const FailureMapper(),
  })  : _remote = remote,
        _firebaseAuth = firebaseAuth,
        _deviceInfo = deviceInfo,
        _push = pushNotifications,
        _config = config;

  final AuthRemoteDataSource _remote;
  final FirebaseAuthDataSource _firebaseAuth;
  final DeviceInfoService _deviceInfo;
  final PushNotificationService _push;
  final AppConfig _config;
  @override
  final FailureMapper failureMapper;

  @override
  Future<Result<User>> login(LoginCredentials credentials) {
    return guard(() async {
      final payload = UserMapper.toLoginRequest(
        credentials,
        pushToken: await _push.getToken(),
        deviceId: await _deviceInfo.getDeviceId(),
        appVersion: _config.appVersion,
      );
      return UserMapper.toEntity(await _remote.login(payload));
    });
  }

  @override
  Future<Result<String?>> checkEmailAvailability(String email) {
    return guard(() => _remote.checkEmail(email));
  }

  @override
  Future<Result<void>> verifyEmail({
    required String email,
    required String code,
  }) {
    return guardVoid(() => _remote.verifyEmail(email: email, code: code));
  }

  @override
  Future<Result<User>> register(RegisterParams params) {
    return guard(() async {
      await _firebaseAuth.createAccount(
        email: params.email,
        password: params.password,
      );
      final payload = UserMapper.toRegisterRequest(
        params,
        pushToken: await _push.getToken(),
        appVersion: _config.appVersion,
      );
      return UserMapper.toEntity(await _remote.register(payload));
    });
  }

  @override
  Future<Result<void>> sendVerificationCode(String email) {
    return guardVoid(() => _remote.sendVerificationCode(email));
  }

  @override
  Future<Result<void>> verifyResetCode({
    required String email,
    required String code,
  }) {
    return guardVoid(
      () => _remote.checkVerificationCode(email: email, code: code),
    );
  }

  @override
  Future<Result<void>> setNewPassword({
    required String email,
    required String newPassword,
  }) {
    return guardVoid(
      () => _remote.setNewPassword(email: email, newPassword: newPassword),
    );
  }
}
