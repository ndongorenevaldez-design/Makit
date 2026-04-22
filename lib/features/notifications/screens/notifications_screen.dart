import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:makit/core/services/notification_service.dart'; // Adjust import path

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Consumer<NotificationService>(
        builder: (context, notificationService, child) {
          final notifications = notificationService.messages;

          if (notifications.isEmpty) {
            return const Center(
              child: Text('No notifications received yet.'),
            );
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(notification.title),
                subtitle: Text(notification.body),
                trailing: Text(_formatDateTime(notification.receivedAt)),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDateTime(DateTime datetime) {
    // Simple formatting, customize as needed
    final time = datetime.toLocal().toIso8601String().substring(11, 16);
    return time;
  }
}
