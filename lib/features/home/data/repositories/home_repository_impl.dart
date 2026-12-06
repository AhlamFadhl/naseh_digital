import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/core/result/repository_guard.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/services/device_info_service.dart';
import 'package:naseh_digital/core/services/push_notification_service.dart';
import 'package:naseh_digital/features/home/data/datasources/home_remote_datasource.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';
import 'package:naseh_digital/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl with RepositoryGuard implements HomeRepository {
  HomeRepositoryImpl({
    required HomeRemoteDataSource remote,
    required DeviceInfoService deviceInfo,
    required PushNotificationService pushNotifications,
    required AppConfig config,
    this.failureMapper = const FailureMapper(),
  })  : _remote = remote,
        _deviceInfo = deviceInfo,
        _push = pushNotifications,
        _config = config;

  final HomeRemoteDataSource _remote;
  final DeviceInfoService _deviceInfo;
  final PushNotificationService _push;
  final AppConfig _config;
  @override
  final FailureMapper failureMapper;

  @override
  Future<Result<HomeDashboard>> fetchDashboard(int userId) {
    return guard(() async {
      return _remote.fetchDashboard({
        'usr_id': userId,
        'fb_token': await _push.getToken(),
        'device_id': await _safeDeviceId(),
        'ver_no': _config.appVersion,
      });
    });
  }

  Future<String> _safeDeviceId() async {
    try {
      return await _deviceInfo.getDeviceId() ?? '';
    } catch (_) {
      return '';
    }
  }
}
