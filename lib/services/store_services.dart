
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/product.dart';

class StoreServices {
  static const _productsKey='products_cache_v1',_cartKey='cart_cache_v1';
  Future<List<Product>> cachedProducts() async {
    final p=await SharedPreferences.getInstance(),raw=p.getString(_productsKey);
    if(raw==null)return [];
    try{return (jsonDecode(raw) as List).map((e)=>Product.fromMap(Map<String,dynamic>.from(e))).toList();}catch(_){return [];}
  }
  Future<void> saveProducts(List<Product> products)async{
    final p=await SharedPreferences.getInstance();
    await p.setString(_productsKey,jsonEncode(products.map((e)=>{'id':e.id,'category':e.category,'name':e.name,'price':e.price,'imageUrl':e.imageUrl,'isAvailable':e.isAvailable,'description':e.description,'featured':e.featured,'sortOrder':e.sortOrder}).toList()));
  }
  Future<Map<String,int>> cachedCart()async{
    final p=await SharedPreferences.getInstance(),raw=p.getString(_cartKey);if(raw==null)return {};
    try{return Map<String,dynamic>.from(jsonDecode(raw)).map((k,v)=>MapEntry(k,(v as num).toInt()));}catch(_){return {};}
  }
  Future<void> saveCart(Map<String,int> cart)async{final p=await SharedPreferences.getInstance();await p.setString(_cartKey,jsonEncode(cart));}
  List<Product> _demo()=>const [
    Product(id:'P001',category:'القهوة',name:'قهوة يمنية',price:3500,imageUrl:'',isAvailable:true,description:'قهوة يمنية مختارة',featured:true,sortOrder:1),
    Product(id:'P002',category:'العسل',name:'عسل طبيعي',price:8500,imageUrl:'',isAvailable:true,description:'عسل طبيعي',sortOrder:2),
    Product(id:'P003',category:'المنتجات الطبيعية',name:'حناء طبيعية',price:1200,imageUrl:'',isAvailable:true,description:'حناء طبيعية مطحونة',sortOrder:3),
    Product(id:'P004',category:'التمور',name:'تمر فاخر',price:2500,imageUrl:'',isAvailable:true,description:'تمر مختار',sortOrder:4),
    Product(id:'P005',category:'القهوة',name:'بن خولاني',price:5000,imageUrl:'',isAvailable:true,description:'بن خولاني مميز',featured:true,sortOrder:5),
    Product(id:'P006',category:'المنتجات الطبيعية',name:'منتج غير متوفر',price:1800,imageUrl:'',isAvailable:false,description:'مثال توضيحي',sortOrder:6),
  ];
  Future<List<Product>> fetchProducts()async{
    if(AppConfig.productsCsvUrl.isEmpty)return _demo();
    final r=await http.get(Uri.parse(AppConfig.productsCsvUrl)).timeout(const Duration(seconds:20));
    if(r.statusCode!=200)throw Exception('فشل تحميل المنتجات: ${r.statusCode}');
    final rows=const CsvToListConverter().convert(r.body);if(rows.isEmpty)return [];
    final headers=rows.first.map((e)=>e.toString().trim()).toList();final result=<Product>[];
    for(final row in rows.skip(1)){final map=<String,dynamic>{};for(var i=0;i<headers.length&&i<row.length;i++){map[headers[i]]=row[i];}
      final p=Product.fromMap(map);if(p.id.isNotEmpty&&p.name.isNotEmpty)result.add(p);}
    result.sort((a,b){if(a.featured!=b.featured)return a.featured?-1:1;return a.sortOrder.compareTo(b.sortOrder);});return result;
  }
  Future<void> sendToWhatsapp({required String reference,required String name,required String phone,required String address,required String notes,
    required List<Map<String,dynamic>> items,required double total,required String deliveryType,required double deliveryFee,
    required String paymentMethod,required String paymentReference})async{
    final number=AppConfig.whatsappNumber.replaceAll(RegExp(r'[^0-9]'),'');
    if(number.isEmpty)throw Exception('رقم واتساب المتجر غير مضبوط في إعدادات التطبيق.');
    final subtotal=items.fold<double>(0,(s,e)=>s+(e['sum'] as num).toDouble());
    final lines=<String>['طلب جديد من ${AppConfig.storeName}','رقم الطلب: $reference','الاسم: $name','الهاتف: $phone',
      'طريقة الاستلام: $deliveryType','العنوان: $address',if(notes.isNotEmpty)'ملاحظات: $notes','طريقة الدفع: $paymentMethod',
      if(paymentReference.isNotEmpty)'رقم العملية: $paymentReference','----------------',
      ...items.map((e)=>'${e['name']} × ${e['qty']} = ${e['sum']} ${AppConfig.currency}'),
      'قيمة المنتجات: ${subtotal.toStringAsFixed(0)} ${AppConfig.currency}','رسوم التوصيل: ${deliveryFee.toStringAsFixed(0)} ${AppConfig.currency}',
      'الإجمالي: ${total.toStringAsFixed(0)} ${AppConfig.currency}'];
    final uri=Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(lines.join('\n'))}');
    if(!await launchUrl(uri,mode:LaunchMode.externalApplication))throw Exception('تعذر فتح واتساب');
  }
}
