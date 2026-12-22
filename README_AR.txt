تطبيق المتجر - Flutter / Android

النسخة المطورة الخفيفة:
- قراءة المنتجات من Google Sheets المنشور بصيغة CSV.
- بحث وتصنيف المنتجات.
- تخزين المنتجات مؤقتاً محلياً.
- سلة محفوظة محلياً.
- إرسال تفاصيل الطلب إلى واتساب مع رقم مرجعي.
- تسجيل الطلبات عبر Google Apps Script اختياري.
- لا يوجد تتبع لحالات الطلب داخل التطبيق حالياً.
- لا يتم تفريغ السلة عند فتح واتساب؛ التفريغ بعد تأكيد المستخدم فقط.

إعداد التطبيق:
افتح lib/config/app_config.dart وضع:
1. رابط CSV في productsCsvUrl.
2. رقم واتساب المتجر الدولي دون + أو مسافات في whatsappNumber.
3. رابط Google Apps Script في ordersScriptUrl (اختياري).

أعمدة ورقة Products بالترتيب:
id, category, name, price, imageUrl, isAvailable, description
ويمكن إضافة featured و sortOrder في النهاية اختيارياً.

إنشاء ملفات Android والبناء على Windows:
1. ثبّت Flutter و Android Studio.
2. افتح Terminal داخل مجلد المشروع.
3. نفّذ مرة واحدة: flutter create --platforms=android .
4. نفّذ: flutter pub get
5. للتجربة: flutter run
6. لإنشاء APK: flutter build apk --release

ملف APK:
build/app/outputs/flutter-apk/app-release.apk

ملاحظة: يجب نشر Google Sheets على الويب بصيغة CSV. رقم واتساب مثال شكلي: 9677XXXXXXXX.
