import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/api_response.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/core/result/repository_guard.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/notifications/domain/entities/app_notification.dart';
import 'package:naseh_digital/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl
    with RepositoryGuard
    implements NotificationRepository {
  NotificationRepositoryImpl(
    this._client, {
    this.failureMapper = const FailureMapper(),
  });

  final ApiClient _client;
  @override
  final FailureMapper failureMapper;

  @override
  Future<Result<List<AppNotification>>> getNotifications(int userId) {
    return guard(() async {
      final data = await _client.post(
        ApiEndpoints.userNotifications,
        data: {'usr_id': userId},
      );
      return ensureJsonList(data).map(_fromJson).toList();
    });
  }

  AppNotification _fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['not_id'] as int,
      title: (json['not_title'] as String?) ?? '',
      description: (json['not_dscr'] as String?) ?? '',
      sentAt: json['not_datetime'] as String?,
    );
  }
}
