import 'package:flutter/material.dart';
import 'package:shop_app/models/Cart.dart';
import 'package:shop_app/models/Product.dart';
import 'package:shop_app/services/cart_service.dart';
import 'package:shop_app/providers/product_provider.dart';
import 'package:shop_app/providers/notification_provider.dart';
import 'package:shop_app/models/NotificationModel.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService;
  final ProductProvider _productProvider;

  final NotificationProvider _notificationProvider;

  List<Cart> _cartItems = [];
  bool _isLoading = false;

  List<Cart> get cartItems => _cartItems;
  bool get isLoading => _isLoading;

  double get totalAmount {
    double total = 0.0;
    for (var item in _cartItems) {
      total += item.product.price * item.numOfItem;
    }
    return total;
  }

  CartProvider(this._cartService, this._productProvider, this._notificationProvider);

  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      final List<dynamic> data = await _cartService.getCart();
      _cartItems = data.map((item) {
        return Cart(
          product: Product(
            id: item['productId'],
            title: item['title'] ?? "Unknown",
            images: List<String>.from(item['images'] ?? []),
            colors: [], // Colors might not be returned, fallback to empty
            price: (item['price'] as num).toDouble(),
            description: "",
          ),
          numOfItem: item['quantity'],
        );
      }).toList();
    } catch (e) {
      print("Fetch Cart Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addToCart(Product product, int quantity) async {
    print("Attempting to add to cart: ProductID=${product.id}, Qty=$quantity");
    try {
      final success = await _cartService.addToCart(product.id, quantity);
      print("Add to cart response success: $success");
      if (success) {
        // We still call local add to show immediate feedback if we want,
        // but fetching from backend is better for persistence.
        await _notificationProvider.fetchNotifications();
        await fetchCart();
        return true;
      }
      return false;
    } catch (e) {
      print("Add to Cart Error: $e");
      return false;
    }
  }

  Future<void> removeFromCart(int productId) async {
    try {
      final success = await _cartService.removeFromCart(productId);
      if (success) {
        await _notificationProvider.fetchNotifications();
        _cartItems.removeWhere((item) => item.product.id == productId);
        notifyListeners();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<bool> checkout() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _cartService.apiClient.dio.post('/api/orders', data: {
        'totalAmount': totalAmount,
        'cartItems': _cartItems.map((item) => {
          'productId': item.product.id,
          'quantity': item.numOfItem,
        }).toList(),
      });

      if (response.data['success'] == true) {
        _cartItems = [];
        await _notificationProvider.fetchNotifications();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print("Checkout Error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
