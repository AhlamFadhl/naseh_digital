import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:naseh_digital/features/notifications/presentation/cubits/notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({required GetNotificationsUseCase getNotifications})
      : _getNotifications = getNotifications,
        super(const NotificationsState());

  final GetNotificationsUseCase _getNotifications;

  Future<void> load() {
    emit(const NotificationsState());
    return refresh();
  }

  /// Reloads without resetting the list (pull-to-refresh).
  Future<void> refresh() async {
    final result = await _getNotifications();
    emit(result.fold(
      onSuccess: (list) => NotificationsState(
        status: NotificationsStatus.loaded,
        notifications: list,
      ),
      onFailure: (f) => NotificationsState(
        status: NotificationsStatus.failure,
        failure: f,
      ),
    ));
  }
}
