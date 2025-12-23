import 'package:flutter/material.dart';

enum NotificationType { order, chat, delivery, offer }

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationType type;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.type,
    this.isRead = false,
  });

  IconData get icon {
    switch (type) {
      case NotificationType.order:
        return Icons.shopping_bag_outlined;
      case NotificationType.chat:
        return Icons.chat_outlined;
      case NotificationType.delivery:
        return Icons.local_shipping_outlined;
      case NotificationType.offer:
        return Icons.local_offer_outlined;
    }
  }

  Color get color {
    switch (type) {
      case NotificationType.order:
        return Colors.orange;
      case NotificationType.chat:
        return Colors.blue;
      case NotificationType.delivery:
        return Colors.green;
      case NotificationType.offer:
        return Colors.red;
    }
  }
}
