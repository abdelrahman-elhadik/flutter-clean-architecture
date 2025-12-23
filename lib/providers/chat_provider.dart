import 'package:flutter/material.dart';
import '../models/ChatMessage.dart';
import '../services/chat_service.dart';
import '../providers/notification_provider.dart';
import '../models/NotificationModel.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();
  final NotificationProvider? _notificationProvider;
  List<Conversation> _conversations = [];
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = "";

  ChatProvider([this._notificationProvider]);

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Conversation> get conversations {
    if (_searchQuery.isEmpty) return _conversations;
    return _conversations.where((c) {
      final fullName = "${c.firstName} ${c.lastName}".toLowerCase();
      return fullName.contains(_searchQuery.toLowerCase()) || 
             c.lastMessage.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchConversations(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _conversations = await _chatService.getConversations(token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMessages(String token, int otherId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _messages = await _chatService.getMessages(token, otherId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendMessage(String token, int receiverId, String text) async {
    try {
      final newMessage = await _chatService.sendMessage(token, receiverId, text);
      _messages.add(newMessage);
      notifyListeners();
      
      // Trigger notification for local sender (just for demo/feedback)
      // In a real app, this would be for RECEIVED messages
      _notificationProvider?.addNotification(
        title: "Message Sent",
        message: text.startsWith("AUDIO_URL:") ? "Voice message sent successfully." : "Message: $text",
        type: NotificationType.chat,
      );

      // Refresh conversations list so the main chat screen sees the new message
      fetchConversations(token); 
      
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendVoiceMessage(String token, int receiverId, String localPath) async {
    try {
      final String remoteUrl = await _chatService.uploadAudio(token, localPath);
      // We send it as "AUDIO_URL:url" so the UI knows it's a remote file
      return await sendMessage(token, receiverId, "AUDIO_URL:$remoteUrl");
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _messages = [];
    notifyListeners();
  }
}
