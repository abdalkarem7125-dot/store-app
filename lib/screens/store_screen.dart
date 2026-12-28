
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/store_services.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});
  @override State<StoreScreen> createState()=>_StoreScreenState();
}
class _StoreScreenState extends State<StoreScreen> {
  final service=StoreServices();
  final search=TextEditingController();
  List<Product> products=[];
  bool loading=true;
  String category='الكل';
  @override void initState(){super.initState();load();}
  @override void dispose(){search.dispose();super.dispose();}
  Future<void> load() async {
    final old=await service.cachedProducts();
    if(mounted&&old.isNotEmpty){setState(()=>products=old);context.read<CartProvider>().register(old);}
    try{
      final fresh=await service.fetchProducts();
      await service.saveProducts(fresh);
      if(!mounted)return;
      setState(()=>products=fresh);
      context.read<CartProvider>().register(fresh);
    }catch(_){if(mounted&&products.isEmpty)setState(()=>loading=false);}
    if(mounted)setState(()=>loading=false);
  }
  @override Widget build(BuildContext context){
    final cats=['الكل',...products.map((p)=>p.category).where((e)=>e.isNotEmpty).toSet().toList()..sort()];
    final q=search.text.trim().toLowerCase();
    final shown=products.where((p)=>(category=='الكل'||p.category==category)&&(q.isEmpty||p.name.toLowerCase().contains(q)||p.description.toLowerCase().contains(q))).toList();
    return Scaffold(
      appBar:AppBar(title:const Text(AppConfig.storeName,style:TextStyle(fontWeight:FontWeight.bold)),actions:[
        Consumer<CartProvider>(builder:(_,cart,__)=>IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CartScreen())),icon:Badge(label:Text('${cart.count}'),child:const Icon(Icons.shopping_bag_outlined))))
      ]),
      body:Column(children:[
        Container(width:double.infinity,margin:const EdgeInsets.all(14),padding:const EdgeInsets.all(20),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:const LinearGradient(colors:[Color(0xFF075E59),Color(0xFF11998E)])),
          child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('أهلاً بك في متجرنا',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.bold)),
            SizedBox(height:5),Text('تسوق منتجاتك المفضلة بسهولة',style:TextStyle(color:Colors.white70))
          ])),
        Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:TextField(controller:search,onChanged:(_)=>setState((){}),
          decoration:InputDecoration(hintText:'ابحث عن منتج...',prefixIcon:const Icon(Icons.search),filled:true,
            border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none)))),
        SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.all(6),
          children:cats.map((c)=>Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:ChoiceChip(label:Text(c),selected:category==c,onSelected:(_)=>setState(()=>category=c)))).toList())),
        Expanded(child:loading&&products.isEmpty?const Center(child:CircularProgressIndicator()):
          RefreshIndicator(onRefresh:load,child:shown.isEmpty?ListView(children:const [SizedBox(height:140),Center(child:Text('لا توجد منتجات'))]):
            GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:.68,crossAxisSpacing:10,mainAxisSpacing:10),
              itemCount:shown.length,itemBuilder:(_,i)=>ProductCard(product:shown[i]))))
      ])
    );
  }
}
class ProductCard extends StatelessWidget{
  final Product product;const ProductCard({super.key,required this.product});
  @override Widget build(BuildContext context)=>Card(clipBehavior:Clip.antiAlias,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Expanded(child:product.imageUrl.isEmpty?Container(color:const Color(0xFFE7F1EF),child:const Icon(Icons.inventory_2_outlined,size:52,color:Color(0xFF087E78))):
      Image.network(product.imageUrl,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.image_not_supported_outlined))),
    Padding(padding:const EdgeInsets.fromLTRB(9,8,9,2),child:Text(product.name,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold))),
    Padding(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),child:Text('${product.price.toStringAsFixed(0)} ${AppConfig.currency}',style:const TextStyle(color:Color(0xFF087E78),fontWeight:FontWeight.bold))),
    Padding(padding:const EdgeInsets.all(8),child:FilledButton(onPressed:product.isAvailable?()=>context.read<CartProvider>().add(product):null,child:Text(product.isAvailable?'أضف للسلة':'غير متوفر')))
  ]));
}
class CartScreen extends StatefulWidget{const CartScreen({super.key});@override State<CartScreen> createState()=>_CartScreenState();}
class _CartScreenState extends State<CartScreen>{
  final name=TextEditingController(),phone=TextEditingController(),address=TextEditingController(),notes=TextEditingController(),paymentRef=TextEditingController();
  String delivery='توصيل إلى العنوان',payment='الدفع عند الاستلام';bool sending=false;
  static const fee=1000.0;
  @override void dispose(){name.dispose();phone.dispose();address.dispose();notes.dispose();paymentRef.dispose();super.dispose();}
  String orderRef(){final n=DateTime.now();return 'SN-${n.year}${n.month.toString().padLeft(2,'0')}${n.day.toString().padLeft(2,'0')}-${n.microsecondsSinceEpoch.toString().substring(8,11)}';}
  Widget field(TextEditingController c,String label,{TextInputType? type,int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:c,keyboardType:type,maxLines:lines,decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));
  Future<void> send(CartProvider cart)async{
    if(name.text.trim().isEmpty||phone.text.trim().isEmpty||(delivery=='توصيل إلى العنوان'&&address.text.trim().isEmpty)){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أكمل الاسم ورقم الهاتف والعنوان')));return;}
    if(payment!='الدفع عند الاستلام'&&paymentRef.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أدخل رقم عملية الدفع أو الحوالة')));return;}
    setState(()=>sending=true);
    try{
      final items=cart.lines.map((e)=>{'id':e.key.id,'name':e.key.name,'price':e.key.price,'qty':e.value,'sum':e.key.price*e.value}).toList();
      final shipping=delivery=='توصيل إلى العنوان'?fee:0.0;
      await StoreServices().sendToWhatsapp(reference:orderRef(),name:name.text.trim(),phone:phone.text.trim(),
        address:delivery=='استلام من المتجر'?'استلام من المتجر':address.text.trim(),notes:notes.text.trim(),items:items,
        total:cart.total+shipping,deliveryType:delivery,deliveryFee:shipping,paymentMethod:payment,paymentReference:paymentRef.text.trim());
      if(!mounted)return;
      final clear=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(title:const Text('تم فتح واتساب'),
        content:const Text('راجع تفاصيل الطلب وأرسل الرسالة داخل واتساب. لن تُفرّغ السلة إلا بعد تأكيدك.'),
        actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('الاحتفاظ بالسلة')),
          FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('أرسلت الطلب'))]));
      if(clear==true){await cart.clear();if(mounted)Navigator.pop(context);}
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Exception: ',''))));}
    finally{if(mounted)setState(()=>sending=false);}
  }
  Widget totalRow(String label,double value,{bool bold=false})=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
    Text(label,style:TextStyle(fontWeight:bold?FontWeight.bold:FontWeight.normal)),Text('${value.toStringAsFixed(0)} ${AppConfig.currency}',style:TextStyle(fontWeight:bold?FontWeight.bold:FontWeight.normal,fontSize:bold?18:14))]));
  @override Widget build(BuildContext context){
    final cart=context.watch<CartProvider>();final shipping=delivery=='توصيل إلى العنوان'?fee:0.0;
    return Scaffold(appBar:AppBar(title:const Text('سلة المشتريات')),body:cart.lines.isEmpty?const Center(child:Text('السلة فارغة')):
      ListView(padding:const EdgeInsets.all(16),children:[
        ...cart.lines.map((e)=>Card(child:ListTile(title:Text(e.key.name),subtitle:Text('${e.key.price.toStringAsFixed(0)} × ${e.value}'),
          trailing:Wrap(children:[IconButton(onPressed:()=>cart.minus(e.key),icon:const Icon(Icons.remove_circle_outline)),Text('${e.value}'),
            IconButton(onPressed:()=>cart.add(e.key),icon:const Icon(Icons.add_circle_outline)),IconButton(onPressed:()=>cart.remove(e.key),icon:const Icon(Icons.delete_outline))])))),
        const Divider(height:28),const Text('بيانات العميل',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:10),
        field(name,'اسم العميل'),field(phone,'رقم الهاتف',type:TextInputType.phone),
        const Text('طريقة الاستلام'),DropdownButtonFormField<String>(value:delivery,decoration:const InputDecoration(border:OutlineInputBorder()),
          items:const [DropdownMenuItem(value:'توصيل إلى العنوان',child:Text('توصيل إلى العنوان')),DropdownMenuItem(value:'استلام من المتجر',child:Text('استلام من المتجر'))],onChanged:(v)=>setState(()=>delivery=v!)),
        if(delivery=='توصيل إلى العنوان')...[
          const SizedBox(height:10),field(address,'العنوان بالتفصيل'),const Text('رسوم توصيل تجريبية: 1,000 ر.ي',style:TextStyle(color:Colors.grey))],
        const SizedBox(height:14),const Text('طريقة الدفع'),DropdownButtonFormField<String>(value:payment,decoration:const InputDecoration(border:OutlineInputBorder()),
          items:const [DropdownMenuItem(value:'الدفع عند الاستلام',child:Text('الدفع عند الاستلام')),DropdownMenuItem(value:'جيب',child:Text('جيب')),DropdownMenuItem(value:'جوالي',child:Text('جوالي')),DropdownMenuItem(value:'حوالة',child:Text('حوالة'))],
          onChanged:(v)=>setState(()=>payment=v!)),
        if(payment!='الدفع عند الاستلام')...[
          const SizedBox(height:10),field(paymentRef,'رقم الإيداع / الحوالة'),
          const Text('إدخال الرقم لا يعني تأكيد استلام المبلغ؛ يتحقق المتجر من العملية.',style:TextStyle(fontSize:12,color:Colors.grey))],
        const SizedBox(height:10),field(notes,'ملاحظات إضافية (اختياري)',lines:2),const Divider(height:26),
        totalRow('قيمة المنتجات',cart.total),totalRow('رسوم التوصيل',shipping),const Divider(),totalRow('الإجمالي النهائي',cart.total+shipping,bold:true),
        const SizedBox(height:14),FilledButton.icon(onPressed:sending?null:()=>send(cart),
          icon:sending?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.chat),
          label:Text(sending?'جارٍ تجهيز الطلب':'متابعة الطلب عبر واتساب')),
        const SizedBox(height:8),const Text('نسخة معاينة: المنتجات ورسوم التوصيل والأسعار المعروضة تجريبية.',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:Colors.grey))
      ]));
  }
}
