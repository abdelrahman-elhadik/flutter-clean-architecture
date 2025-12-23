import 'package:dio/dio.dart';
import 'package:shop_app/core/api_client.dart';

class CartService {
  final ApiClient _apiClient;
  ApiClient get apiClient => _apiClient;

  CartService(this._apiClient);

  Future<List<dynamic>> getCart() async {
    try {
      final response = await _apiClient.dio.get('/api/cart');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> addToCart(int productId, int quantity) async {
    try {
      final response = await _apiClient.dio.post('/api/cart', data: {
        'productId': productId,
        'quantity': quantity,
      });
      return response.data['success'] ?? false;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> removeFromCart(int productId) async {
    try {
      final response = await _apiClient.dio.delete('/api/cart/$productId');
      return response.data['success'] ?? false;
    } catch (e) {
      rethrow;
    }
  }
}
