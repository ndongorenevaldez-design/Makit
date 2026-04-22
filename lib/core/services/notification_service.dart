import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '/core/constants/global_keys.dart';

class NotificationMessage {
  final String title;
  final String body;
  final DateTime receivedAt;

  NotificationMessage({
    required this.title,
    required this.body,
    required this.receivedAt,
  });
}

class NotificationService extends ChangeNotifier {


  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final List<NotificationMessage> _messages = [];

  List<NotificationMessage> get messages => List.unmodifiable(_messages);

  Future<void> init() async {
    final androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) async {
        _handleNotificationTap(details.payload);
      },
    );

    // FirebaseMessaging logic intentionally removed for mock setup
  }

  void _handleMessage(dynamic message) {
    // Stub
  }
    final notification = NotificationMessage(
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? '',
      receivedAt: DateTime.now(),
    );
    _messages.insert(0, notification); // latest first
    notifyListeners();
  }

  Future<void> _showLocalNotification(dynamic message) async {
    final androidDetails = AndroidNotificationDetails(
      'default_channel',
      'General Notifications',
      channelDescription: 'General notifications for the app',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    final darwinDetails = DarwinNotificationDetails();

    final notificationDetails =
        NotificationDetails(android: androidDetails, iOS: darwinDetails);

    await _localNotificationsPlugin.show(
      message.hashCode,
      'Notification',
      '',
      notificationDetails,
      payload: '',
    );
  }

  void _handleNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;

    try {
      final Map<String, dynamic> data = jsonDecode(payload);
      final String? route = data['route'];
      if (route != null && rootNavigatorKey.currentState != null) {
        rootNavigatorKey.currentState!.pushNamed(route);
      }
    } catch (e) {
      debugPrint('Error parsing notification payload or navigating: $e');
    }
  }
}
