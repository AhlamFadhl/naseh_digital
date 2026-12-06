/// Id of the newest notification the user has already opened.
abstract class LastSeenNotificationStore {
  int read();

  Future<void> write(int notificationId);
}
