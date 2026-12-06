import 'package:hive/hive.dart';

/// Keys used by [LocalStorage]. Values match the legacy Hive keys so that
/// not-yet-migrated screens keep reading the same data.
abstract final class StorageKeys {
  static const String isLoggedIn = 'isLoggedIn';
  static const String userId = 'id';
  static const String userName = 'name';
  static const String userEmail = 'email';
  static const String userPhone = 'phone';
  static const String userType = 'typeUser';
  static const String projectName = 'projectName';
  static const String pushToken = 'token';
  static const String provider = 'provider';
  static const String projectOwner = 'prj_owner';
  static const String projectIdea = 'prj_idea';
  static const String projectCity = 'prj_city';
  static const String projectDirectorate = 'prj_drct';
  static const String projectLocation = 'prj_location';
  static const String projectAge = 'prj_age';
  static const String projectType = 'prj_type';
  static const String lastSeenNotification = 'last_seen_notification';
  static const String evaluationResultPrefix = 'EResult';

  static String evaluationResult(int userId) => '$evaluationResultPrefix$userId';
}

/// Simple key/value store abstraction.
abstract class LocalStorage {
  T? read<T>(String key);

  Future<void> write(String key, Object? value);

  Future<void> delete(String key);
}

class HiveLocalStorage implements LocalStorage {
  HiveLocalStorage(this._box);

  final Box<dynamic> _box;

  @override
  T? read<T>(String key) {
    final value = _box.get(key);
    return value is T ? value : null;
  }

  @override
  Future<void> write(String key, Object? value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);
}

/// Names of the Hive boxes used by the app.
abstract final class StorageBoxes {
  static const String general = 'general_box';
  static const String evaluation = 'evaluation_box';
}
