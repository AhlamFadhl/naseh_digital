import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/core/services/push_notification_service.dart';
import 'package:naseh_digital/core/services/remote_config_loader.dart';
import 'package:naseh_digital/core/storage/local_storage.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';

/// What the app needs to know to pick its initial route.
class BootstrapResult {
  const BootstrapResult({required this.isLoggedIn, required this.isEvaluated});

  final bool isLoggedIn;
  final bool isEvaluated;
}

/// Runs the ordered startup steps (Facade over app initialization).
abstract final class AppBootstrap {
  static Future<BootstrapResult> run() async {
    _configureSystemUi();
    await _initializeFirebase();
    final config = await _loadConfig();
    final localStorage = await _openStorage();
    await configureDependencies(config: config, localStorage: localStorage);
    await _initPushNotifications();
    return _restoreSession();
  }

  static void _configureSystemUi() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }

  static Future<void> _initializeFirebase() => Firebase.initializeApp();

  static Future<AppConfig> _loadConfig() {
    return RemoteConfigLoader(FirebaseRemoteConfig.instance).load();
  }

  static Future<LocalStorage> _openStorage() async {
    await Hive.initFlutter();
    final generalBox = await Hive.openBox(StorageBoxes.general);
    await Hive.openBox(StorageBoxes.evaluation);
    return HiveLocalStorage(generalBox);
  }

  static Future<void> _initPushNotifications() {
    return sl<PushNotificationService>().initialize();
  }

  static Future<BootstrapResult> _restoreSession() async {
    final session = sl<SessionManager>();
    await session.restoreSession();
    return BootstrapResult(
      isLoggedIn: session.isLoggedIn,
      isEvaluated: session.isEvaluated,
    );
  }
}
