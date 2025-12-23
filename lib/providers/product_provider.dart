import 'package:flutter/material.dart';
import 'package:shop_app/models/Product.dart';
import 'package:shop_app/models/Banner.dart';
import 'package:shop_app/services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService;

  List<Product> _products = [];
  List<Product> _homeProducts = []; // New separate list for Home screen
  List<HomeBanner> _banners = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => _products;
  List<Product> get popularProducts => _homeProducts.where((p) => p.isPopular).toList();
  List<HomeBanner> get banners => _banners;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ProductProvider(this._productService);

  String? _selectedCategory;
  String? _searchQuery;

  String? get selectedCategory => _selectedCategory;
  String? get searchQuery => _searchQuery;

  Future<void> fetchHomeData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _productService.getProducts(), // Fetch all for home
        _productService.getBanners(),
      ]);
      _homeProducts = results[0] as List<Product>;
      _banners = results[1] as List<HomeBanner>;
      print("Fetched ${_homeProducts.length} home products");
      print("Popular products count: ${popularProducts.length}");
    } catch (e) {
      print("Error fetching home data: $e");
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProducts({String? category, String? search, bool? popular, bool? favourite}) async {
    _isLoading = true;
    _error = null;
    _selectedCategory = category;
    _searchQuery = search;
    notifyListeners();

    try {
      _products = await _productService.getProducts(
        category: category,
        search: search,
        popular: popular,
        favourite: favourite,
      );
      print("Fetched ${_products.length} products for search/filter");
    } catch (e) {
      print("Error fetching filtered products: $e");
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavourite(Product product) async {
    try {
      final updatedProduct = await _productService.toggleFavourite(product.id);
      
      // Update in _products list
      int index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = updatedProduct;
      }

      // Update in _homeProducts list
      int homeIndex = _homeProducts.indexWhere((p) => p.id == product.id);
      if (homeIndex != -1) {
        _homeProducts[homeIndex] = updatedProduct;
      }

      notifyListeners();
    } catch (e) {
      print("Error toggling favourite: $e");
    }
  }
}
