import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/notifications/domain/entities/app_notification.dart';

enum NotificationsStatus { loading, loaded, failure }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.loading,
    this.notifications = const [],
    this.failure,
  });

  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final AppFailure? failure;

  @override
  List<Object?> get props => [status, notifications, failure];
}
