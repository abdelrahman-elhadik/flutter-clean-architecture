import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_app/core/api_client.dart';
import '../models/NotificationModel.dart';

class NotificationProvider with ChangeNotifier {
  final ApiClient _apiClient;
  List<NotificationModel> _notifications = [];
  bool _isNotificationEnabled = true;

  List<NotificationModel> get notifications => _notifications;
  bool get isNotificationEnabled => _isNotificationEnabled;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  NotificationProvider(this._apiClient) {
    _loadSettings();
    // Don't fetch here if token might be missing, 
    // fetchNotifications() will be called when user logins or app starts with token
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isNotificationEnabled = prefs.getBool('allow_notifications') ?? true;
    notifyListeners();
  }

  Future<void> fetchNotifications() async {
    try {
      final response = await _apiClient.dio.get('/api/notifications');
      final List<dynamic> data = response.data;
      _notifications = data.map((item) => NotificationModel(
        id: item['id'].toString(),
        title: item['title'],
        message: item['message'],
        type: _parseType(item['type']),
        isRead: item['isRead'] == 1 || item['isRead'] == true,
        createdAt: DateTime.parse(item['createdAt']),
      )).toList();
      notifyListeners();
    } catch (e) {
      print("Fetch Notifications Error: $e");
    }
  }

  NotificationType _parseType(String type) {
    switch (type) {
      case 'order': return NotificationType.order;
      case 'chat': return NotificationType.chat;
      case 'delivery': return NotificationType.delivery;
      case 'offer': return NotificationType.offer;
      default: return NotificationType.offer;
    }
  }

  Future<void> setNotificationEnabled(bool value) async {
    _isNotificationEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('allow_notifications', value);
    notifyListeners();
  }

  void addNotification({
    required String title,
    required String message,
    required NotificationType type,
  }) {
    // This is now handled by the backend when certain actions occur
    // But we can keep it for local feedback if needed, then re-fetch
    fetchNotifications();
  }

  Future<void> markAsRead(String id) async {
    try {
      await _apiClient.dio.put('/api/notifications/$id/read');
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index].isRead = true;
        notifyListeners();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiClient.dio.put('/api/notifications/read-all');
      for (var n in _notifications) {
        n.isRead = true;
      }
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  Future<void> clearAll() async {
    try {
      await _apiClient.dio.delete('/api/notifications');
      _notifications = [];
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }
}
