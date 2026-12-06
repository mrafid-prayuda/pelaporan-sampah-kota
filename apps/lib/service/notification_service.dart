import 'dart:convert';
import 'package:apps/main.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/service/api_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static Future<void> initNotification(String userId) async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('Izin notifikasi diberikan');
    }
    String? token = await _fcm.getToken();
    if (token != null) {
      debugPrint("FCM Token: $token");
      await _sendTokenToBackend(userId, token);
    }
    _fcm.onTokenRefresh.listen((newToken) {
      _sendTokenToBackend(userId, newToken);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationClick(message);
    });
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationClick(initialMessage);
    }
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("Notifikasi Foreground Masuk: ${message.notification?.title}");
    });
  }

  static Future<void> _sendTokenToBackend(String userId, String token) async {
    try {
      final url = Uri.parse('${ApiService.baseUrl}/user/update-fcm-token');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId, 'fcmToken': token}),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ FCM Token berhasil disimpan di backend.");
      } else {
        debugPrint("❌ Gagal menyimpan FCM Token: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error send token: $e");
    }
  }

  static void _handleNotificationClick(RemoteMessage message) {
    if (message.data.containsKey('route')) {
      String targetRoute = message.data['route'];
      debugPrint("🚀 Pindah ke route: $targetRoute");
      navigatorKey.currentState?.pushNamed(targetRoute);
    }
  }
}
