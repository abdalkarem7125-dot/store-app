import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/product.dart';

class StoreServices {
  static const _productsKey = 'products_cache_v1';
  static const _cartKey = 'cart_cache_v1';

  Future<List<Product>> cachedProducts() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_productsKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((e) =>
        Product.fromMap(Map<String, dynamic>.from(e))).toList();
    } catch (_) { return []; }
  }

  Future<void> saveProducts(List<Product> products) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_productsKey, jsonEncode(products.map((e) => {
      'id':e.id, 'category':e.category, 'name':e.name, 'price':e.price,
      'imageUrl':e.imageUrl, 'isAvailable':e.isAvailable,
      'description':e.description, 'featured':e.featured, 'sortOrder':e.sortOrder
    }).toList()));
  }

  Future<Map<String, int>> cachedCart() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_cartKey);
    if (raw == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw))
        .map((k,v) => MapEntry(k, (v as num).toInt()));
    } catch (_) { return {}; }
  }

  Future<void> saveCart(Map<String, int> cart) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_cartKey, jsonEncode(cart));
  }

  Future<List<Product>> fetchProducts() async {
    if (AppConfig.productsCsvUrl.isEmpty) {
      throw Exception('أضف رابط Google Sheets CSV في lib/config/app_config.dart');
    }
    final response = await http.get(Uri.parse(AppConfig.productsCsvUrl))
      .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('فشل تحميل المنتجات، رمز الاستجابة: ${response.statusCode}');
    }
    final rows = const CsvToListConverter().convert(response.body);
    if (rows.isEmpty) return [];
    final headers = rows.first.map((e) => e.toString().trim()).toList();
    final result = <Product>[];
    for (final row in rows.skip(1)) {
      final map = <String, dynamic>{};
      for (var i=0; i<headers.length && i<row.length; i++) {
        map[headers[i]] = row[i];
      }
      final item = Product.fromMap(map);
      if (item.id.isNotEmpty && item.name.isNotEmpty) result.add(item);
    }
    result.sort((a,b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return result;
  }

  Future<void> sendToWhatsapp({
    required String reference, required String name, required String phone,
    required String address, required String notes,
    required List<Map<String, dynamic>> items, required double total,
  }) async {
    final number = AppConfig.whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.isEmpty) throw Exception('أضف رقم واتساب المتجر في app_config.dart');
    final lines = <String>[
      'طلب جديد من ${AppConfig.storeName}', 'رقم الطلب: $reference',
      'الاسم: $name', 'الهاتف: $phone', 'العنوان: $address',
      if (notes.isNotEmpty) 'ملاحظات: $notes', '----------------',
      ...items.map((e) => '${e['name']} × ${e['qty']} = ${e['sum']} ${AppConfig.currency}'),
      'الإجمالي: ${total.toStringAsFixed(0)} ${AppConfig.currency}',
    ];
    final uri = Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(lines.join('\n'))}');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('تعذر فتح واتساب');
    }
  }

  Future<bool> logOrderOptional(Map<String, dynamic> order) async {
    if (AppConfig.ordersScriptUrl.isEmpty) return false;
    try {
      final r = await http.post(Uri.parse(AppConfig.ordersScriptUrl),
        headers: {'Content-Type':'application/json'}, body: jsonEncode(order))
        .timeout(const Duration(seconds: 20));
      return r.statusCode >= 200 && r.statusCode < 300;
    } catch (_) { return false; }
  }
}
