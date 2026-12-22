import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_config.dart';
import 'providers/cart_provider.dart';
import 'screens/store_screen.dart';
import 'services/store_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final service = StoreServices();
  final cart = CartProvider(service);
  await cart.restore();
  runApp(StoreApp(cart: cart));
}

class StoreApp extends StatelessWidget {
  final CartProvider cart;
  const StoreApp({super.key, required this.cart});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: cart,
    child: MaterialApp(
      title: AppConfig.storeName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087E78))),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl, child: child ?? const SizedBox()),
      home: const StoreScreen(),
    ),
  );
}
