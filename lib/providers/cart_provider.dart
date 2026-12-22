import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/store_services.dart';

class CartProvider extends ChangeNotifier {
  final StoreServices service;
  final Map<String, Product> _products = {};
  final Map<String, int> quantities = {};
  CartProvider(this.service);

  int get count => quantities.values.fold(0, (a,b) => a+b);
  double get total => quantities.entries.fold(0, (s,e) =>
    s + (_products[e.key]?.price ?? 0) * e.value);
  List<MapEntry<Product,int>> get lines => quantities.entries
    .where((e) => _products.containsKey(e.key))
    .map((e) => MapEntry(_products[e.key]!,e.value)).toList();

  Future<void> restore() async {
    quantities.addAll(await service.cachedCart());
    notifyListeners();
  }
  void register(List<Product> list) {
    for (final p in list) { _products[p.id] = p; }
    notifyListeners();
  }
  Future<void> add(Product p) async {
    _products[p.id] = p;
    quantities.update(p.id,(v)=>v+1,ifAbsent:()=>1);
    await _save();
  }
  Future<void> minus(Product p) async {
    final n = quantities[p.id] ?? 0;
    if (n <= 1) { quantities.remove(p.id); } else { quantities[p.id] = n-1; }
    await _save();
  }
  Future<void> remove(Product p) async { quantities.remove(p.id); await _save(); }
  Future<void> clear() async { quantities.clear(); await _save(); }
  Future<void> _save() async { await service.saveCart(quantities); notifyListeners(); }
}
