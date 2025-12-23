import 'package:dio/dio.dart';
import 'package:shop_app/core/api_client.dart';
import 'package:shop_app/models/Product.dart';
import 'package:shop_app/models/Banner.dart';

class ProductService {
  final ApiClient _apiClient;

  ProductService(this._apiClient);

  Future<List<HomeBanner>> getBanners() async {
    try {
      final response = await _apiClient.dio.get('/api/home/banners');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => HomeBanner.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load banners');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Product>> getProducts({bool? popular, String? category, String? search, bool? favourite}) async {
    try {
      final response = await _apiClient.dio.get(
        '/api/products',
        queryParameters: {
          if (popular != null) 'popular': popular.toString(),
          if (category != null) 'category': category,
          if (search != null) 'search': search,
          if (favourite != null) 'favourite': favourite.toString(),
        },
      );
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Product> getProductDetails(int id) async {
    try {
      final response = await _apiClient.dio.get('/api/products/$id');
      if (response.statusCode == 200) {
        return Product.fromJson(response.data);
      } else {
        throw Exception('Failed to load product details');
      }
    } catch (e) {
      rethrow;
    }
  }
  Future<Product> toggleFavourite(int id) async {
    try {
      final response = await _apiClient.dio.post('/api/products/$id/favourite');
      if (response.statusCode == 200) {
        return Product.fromJson(response.data);
      } else {
        throw Exception('Failed to toggle favourite');
      }
    } catch (e) {
      rethrow;
    }
  }
}
