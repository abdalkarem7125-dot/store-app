import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/store_services.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});
  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final service = StoreServices();
  final search = TextEditingController();
  List<Product> products = [];
  bool loading = true;
  String? error;
  String category = 'الكل';

  @override
  void initState() { super.initState(); load(); }
  @override
  void dispose() { search.dispose(); super.dispose(); }

  Future<void> load() async {
    final old = await service.cachedProducts();
    if (mounted && old.isNotEmpty) {
      setState(() { products = old; loading = false; });
      context.read<CartProvider>().register(old);
    }
    try {
      final fresh = await service.fetchProducts();
      await service.saveProducts(fresh);
      if (!mounted) return;
      setState(() { products = fresh; loading = false; error = null; });
      context.read<CartProvider>().register(fresh);
    } catch (e) {
      if (mounted) setState(() { loading = false; error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['الكل', ...products.map((p)=>p.category)
      .where((e)=>e.isNotEmpty).toSet().toList()..sort()];
    final q = search.text.trim().toLowerCase();
    final shown = products.where((p)=>
      (category=='الكل'||p.category==category) &&
      (q.isEmpty||p.name.toLowerCase().contains(q)||
       p.description.toLowerCase().contains(q))).toList();

    return Scaffold(
      appBar: AppBar(title: const Text(AppConfig.storeName), actions: [
        Consumer<CartProvider>(builder: (_,cart,__) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: TextButton.icon(
            onPressed: ()=>Navigator.push(context,MaterialPageRoute(
              builder: (_)=>const CartScreen())),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text('السلة (${cart.count})')))),
      ]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(
          controller: search, onChanged: (_)=>setState(() {}),
          decoration: const InputDecoration(hintText:'ابحث عن منتج',
            prefixIcon:Icon(Icons.search),border:OutlineInputBorder()))),
        SizedBox(height:46, child: ListView(scrollDirection:Axis.horizontal,
          children: categories.map((c)=>Padding(
            padding:const EdgeInsets.symmetric(horizontal:4),
            child:ChoiceChip(label:Text(c),selected:category==c,
              onSelected:(_)=>setState(()=>category=c)))).toList())),
        if (error!=null && products.isEmpty)
          Padding(padding:const EdgeInsets.all(12),child:Text(error!,textAlign:TextAlign.center)),
        Expanded(child: loading && products.isEmpty
          ? const Center(child:CircularProgressIndicator())
          : RefreshIndicator(onRefresh:load,child:shown.isEmpty
            ? ListView(children:const [SizedBox(height:180),Center(child:Text('لا توجد منتجات'))])
            : GridView.builder(padding:const EdgeInsets.all(10),
              gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:2,childAspectRatio:.68,crossAxisSpacing:10,mainAxisSpacing:10),
              itemCount:shown.length,itemBuilder:(_,i)=>ProductCard(product:shown[i])))),
      ]),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key,required this.product});
  @override
  Widget build(BuildContext context)=>Card(clipBehavior:Clip.antiAlias,
    child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Expanded(child:product.imageUrl.isEmpty
        ?const Icon(Icons.image_outlined,size:54,color:Colors.grey)
        :Image.network(product.imageUrl,fit:BoxFit.cover,
          errorBuilder:(_,__,___)=>const Icon(Icons.broken_image_outlined,size:48))),
      Padding(padding:const EdgeInsets.all(8),child:Text(product.name,
        maxLines:2,overflow:TextOverflow.ellipsis,
        style:const TextStyle(fontWeight:FontWeight.bold))),
      Padding(padding:const EdgeInsets.symmetric(horizontal:8),
        child:Text('${product.price.toStringAsFixed(0)} ${AppConfig.currency}',
          style:const TextStyle(color:Colors.teal,fontWeight:FontWeight.bold))),
      Padding(padding:const EdgeInsets.all(8),child:FilledButton(
        onPressed:product.isAvailable?()=>context.read<CartProvider>().add(product):null,
        child:Text(product.isAvailable?'أضف للسلة':'غير متوفر'))),
    ]));
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState()=>_CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final name=TextEditingController(), phone=TextEditingController(),
    address=TextEditingController(), notes=TextEditingController();
  bool sending=false;
  @override
  void dispose(){name.dispose();phone.dispose();address.dispose();notes.dispose();super.dispose();}

  String reference() {
    final n=DateTime.now();
    final date='${n.year}${n.month.toString().padLeft(2,'0')}${n.day.toString().padLeft(2,'0')}';
    return 'SN-$date-${n.microsecondsSinceEpoch.toString().substring(8,11)}';
  }

  Future<void> send(CartProvider cart) async {
    if(name.text.trim().isEmpty||phone.text.trim().isEmpty||address.text.trim().isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أكمل الاسم ورقم الهاتف والعنوان')));return;
    }
    setState(()=>sending=true);
    final ref=reference();
    final items=cart.lines.map((e)=>{'id':e.key.id,'name':e.key.name,
      'price':e.key.price,'qty':e.value,'sum':e.key.price*e.value}).toList();
    final order={'reference':ref,'createdAt':DateTime.now().toIso8601String(),
      'customerName':name.text.trim(),'customerPhone':phone.text.trim(),
      'address':address.text.trim(),'notes':notes.text.trim(),
      'items':items,'total':cart.total};
    try{
      await serviceLog(order);
      await StoreServices().sendToWhatsapp(reference:ref,name:name.text.trim(),
        phone:phone.text.trim(),address:address.text.trim(),notes:notes.text.trim(),
        items:items,total:cart.total);
      if(!mounted)return;
      await showDialog(context:context,builder:(dialogContext)=>AlertDialog(
        title:const Text('تم فتح واتساب'),
        content:Text('رقم الطلب: $ref\nتأكد من إرسال الرسالة داخل واتساب. السلة لم تُفرّغ.'),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('الاحتفاظ بالسلة')),
          FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:const Text('تأكيد الإرسال وتفريغ السلة')),
        ] )).then((clear) async { if(clear==true){await cart.clear(); if(mounted)Navigator.pop(context);} });
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content:Text(e.toString().replaceFirst('Exception: ',''))));
    }finally{if(mounted)setState(()=>sending=false);}
  }

  Future<void> serviceLog(Map<String,dynamic> order) async {
    await StoreServices().logOrderOptional(order);
  }

  Widget field(TextEditingController c,String label,{TextInputType? type,int lines=1})=>
    Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(
      controller:c,keyboardType:type,maxLines:lines,
      decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));

  @override
  Widget build(BuildContext context){
    final cart=context.watch<CartProvider>();
    return Scaffold(appBar:AppBar(title:const Text('سلة المشتريات')),
      body:cart.lines.isEmpty?const Center(child:Text('السلة فارغة')):
      ListView(padding:const EdgeInsets.all(16),children:[
        ...cart.lines.map((e)=>Card(child:ListTile(title:Text(e.key.name),
          subtitle:Text('${e.key.price.toStringAsFixed(0)} × ${e.value}'),
          trailing:Wrap(children:[
            IconButton(onPressed:()=>cart.minus(e.key),icon:const Icon(Icons.remove_circle_outline)),
            IconButton(onPressed:()=>cart.add(e.key),icon:const Icon(Icons.add_circle_outline)),
            IconButton(onPressed:()=>cart.remove(e.key),icon:const Icon(Icons.delete_outline)),
          ])))),
        const Divider(),
        Text('الإجمالي: ${cart.total.toStringAsFixed(0)} ${AppConfig.currency}',
          style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        const SizedBox(height:18),const Text('بيانات التوصيل',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        const SizedBox(height:10),
        field(name,'اسم العميل'),field(phone,'رقم الهاتف',type:TextInputType.phone),
        field(address,'العنوان'),field(notes,'ملاحظات (اختياري)',lines:3),
        FilledButton.icon(onPressed:sending?null:()=>send(cart),
          icon:sending?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.send),
          label:Text(sending?'جارٍ تجهيز الطلب':'إرسال الطلب عبر واتساب')),
      ]));
  }
}
