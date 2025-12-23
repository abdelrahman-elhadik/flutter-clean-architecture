import 'package:dio/dio.dart';
import '../constants.dart';
import '../models/ChatMessage.dart';

class ChatService {
  final Dio _dio = Dio(BaseOptions(baseUrl: '$kBaseUrl/api/chat'));

  Future<List<Conversation>> getConversations(String token) async {
    try {
      final response = await _dio.get(
        '/conversations',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return (response.data as List).map((e) => Conversation.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ChatMessage>> getMessages(String token, int otherId) async {
    try {
      final response = await _dio.get(
        '/messages/$otherId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return (response.data as List).map((e) => ChatMessage.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ChatMessage> sendMessage(String token, int receiverId, String text) async {
    try {
       final response = await _dio.post(
        '/send',
        data: {'receiverId': receiverId, 'text': text},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return ChatMessage.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<String> uploadAudio(String token, String filePath) async {
    try {
      final String fileName = filePath.split('/').last;
      final FormData formData = FormData.fromMap({
        "audio": await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dio.post(
        '/upload-audio',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      
      return response.data['url'];
    } catch (e) {
      rethrow;
    }
  }
}
