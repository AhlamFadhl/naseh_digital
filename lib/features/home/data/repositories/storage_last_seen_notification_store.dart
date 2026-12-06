import 'package:naseh_digital/core/storage/local_storage.dart';
import 'package:naseh_digital/features/home/domain/repositories/last_seen_notification_store.dart';

class StorageLastSeenNotificationStore implements LastSeenNotificationStore {
  StorageLastSeenNotificationStore(this._storage);

  final LocalStorage _storage;

  @override
  int read() => _storage.read<int>(StorageKeys.lastSeenNotification) ?? 0;

  @override
  Future<void> write(int notificationId) =>
      _storage.write(StorageKeys.lastSeenNotification, notificationId);
}
