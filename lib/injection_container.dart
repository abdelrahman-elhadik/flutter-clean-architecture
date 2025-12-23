import 'package:get_it/get_it.dart';
import 'package:shop_app/core/api_client.dart';
import 'package:shop_app/services/product_service.dart';
import 'package:shop_app/services/auth_service.dart';
import 'package:shop_app/services/cart_service.dart';
import 'package:shop_app/providers/product_provider.dart';
import 'package:shop_app/providers/auth_provider.dart';
import 'package:shop_app/providers/cart_provider.dart';
import 'package:shop_app/providers/chat_provider.dart';
import 'package:shop_app/services/chat_service.dart';
import 'package:shop_app/providers/notification_provider.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  sl.registerLazySingleton(() => ApiClient());

  // Services
  sl.registerLazySingleton(() => ProductService(sl()));
  sl.registerLazySingleton(() => AuthService(sl()));
  sl.registerLazySingleton(() => CartService(sl()));
  sl.registerLazySingleton(() => ChatService());

  // Providers
  sl.registerFactory(() => ProductProvider(sl()));
  sl.registerFactory(() => AuthProvider(sl()));
  sl.registerLazySingleton(() => NotificationProvider(sl()));
  sl.registerFactory(() => CartProvider(sl(), sl(), sl()));
  sl.registerFactory(() => ChatProvider(sl()));
}
