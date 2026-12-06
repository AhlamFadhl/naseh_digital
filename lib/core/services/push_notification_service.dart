import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

abstract class PushNotificationService {
  Future<void> initialize();

  /// Returns the FCM token, or an empty string when unavailable.
  Future<String> getToken();
}

Future<void> firebaseBackgroundMessageHandler(RemoteMessage message) async {}

class FirebasePushNotificationService implements PushNotificationService {
  FirebasePushNotificationService(this._messaging);

  final FirebaseMessaging _messaging;
  static const String _allUsersTopic = 'all';

  @override
  Future<void> initialize() async {
    unawaited(_messaging.requestPermission());
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);
    FirebaseMessaging.onMessage.listen(_logMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_logMessage);
    await _subscribeToAllUsers();
  }

  @override
  Future<String> getToken() async {
    try {
      return await _messaging.getToken() ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> _subscribeToAllUsers() async {
    try {
      await _messaging.subscribeToTopic(_allUsersTopic);
    } catch (e) {
      debugPrint('Failed to subscribe to topic: $e');
    }
  }

  void _logMessage(RemoteMessage message) {
    debugPrint('Push message: ${message.messageId} ${message.data}');
  }
}
