import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/notifications/domain/entities/app_notification.dart';

abstract class NotificationRepository {
  Future<Result<List<AppNotification>>> getNotifications(int userId);
}
