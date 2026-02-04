import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class PushNotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> init(String companyId) async {
    await _fcm.requestPermission();
    await _fcm.subscribeToTopic("company_$companyId");

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint("🔔 ${message.notification?.title}");
    });
  }
}
/*import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class PushNotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init(String companyId) async {
    // Request permission (iOS & Android 13+)
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Subscribe to company topic
    await _messaging.subscribeToTopic('company_$companyId');

    // Foreground message handling
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('🔔 Notification: ${message.notification?.title}');
    });
  }
}
 */