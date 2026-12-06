import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/home/domain/repositories/last_seen_notification_store.dart';
import 'package:naseh_digital/features/notifications/domain/entities/app_notification.dart';
import 'package:naseh_digital/features/notifications/domain/repositories/notification_repository.dart';

/// Loads the user's notifications and remembers the newest one as seen.
class GetNotificationsUseCase {
  GetNotificationsUseCase(this._repository, this._session, this._lastSeen);

  final NotificationRepository _repository;
  final SessionManager _session;
  final LastSeenNotificationStore _lastSeen;

  Future<Result<List<AppNotification>>> call() async {
    final userId = _session.currentUserId;
    if (userId == null) return const FailureResult(UnauthorizedFailure());
    final result = await _repository.getNotifications(userId);
    if (result case Success(:final data) when data.isNotEmpty) {
      await _lastSeen.write(data.first.id);
    }
    return result;
  }
}
