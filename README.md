# متجر صنعاء – تطبيق Android

مشروع Flutter لمتجر إلكتروني خفيف، يعتمد على Google Sheets لعرض المنتجات ولا يحتاج إلى خادم مستقل.

## المزايا
- عرض المنتجات والأقسام مع البحث.
- دعم المنتجات المميزة عبر `featured` وترتيب العرض عبر `sortOrder`.
- حفظ نسخة محلية من المنتجات لاستخدامها عند تعذر الاتصال.
- سلة مشتريات محفوظة محلياً بصيغة JSON.
- إنشاء رقم مرجعي للطلب وإرسال الفاتورة عبر WhatsApp.
- تسجيل الطلبات إلى Google Sheets عبر Google Apps Script بشكل اختياري.
- لا توجد متابعة لحالة الطلب داخل التطبيق في هذه النسخة؛ يمكن إدارة الحالات في جدول الطلبات.
- لا يتم تفريغ السلة عند فتح WhatsApp. التفريغ يتطلب تأكيد المستخدم بعد عودته.

## الإعداد
افتح الملف `lib/config/app_config.dart` وعدّل:
- `productsCsvUrl`: ضع رابط ورقة المنتجات المنشورة بصيغة CSV بدلاً من `YOUR_SHEET_ID`.
- `whatsappNumber`: رقم واتساب المتجر بصيغة دولية دون علامة +.
- `ordersScriptUrl`: رابط نشر Google Apps Script (اختياري).

## أعمدة ورقة Products
`id, category, name, price, imageUrl, isAvailable, description, featured, sortOrder`

الأعمدة الأساسية: `id, category, name, price, imageUrl, isAvailable`.
الوصف والحقول `featured` و`sortOrder` اختيارية.

## تشغيل وبناء APK على Windows
1. ثبّت Flutter وAndroid Studio.
2. فك ضغط المشروع وافتح مجلده في Terminal.
3. أنشئ ملفات منصة Android مرة واحدة:
   `flutter create --platforms=android .`
4. أضف صلاحية الإنترنت داخل `android/app/src/main/AndroidManifest.xml` قبل وسم `<application>`:
   `<uses-permission android:name="android.permission.INTERNET"/>`
5. نزّل الحزم:
   `flutter pub get`
6. شغّل للتجربة:
   `flutter run`
7. أنشئ APK:
   `flutter build apk --release`

ملف APK الناتج:
`build/app/outputs/flutter-apk/app-release.apk`

ملاحظة: يجب نشر ورقة Google Sheets على الويب بصيغة CSV وإتاحة قراءتها للتطبيق.
