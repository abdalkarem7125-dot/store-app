# متجر إلكتروني Flutter
تطبيق متجر عربي RTL مبني باستخدام Flutter.

## المعاينة
عند ترك productsCsvUrl فارغاً تظهر بيانات منتجات تجريبية وأسعار افتراضية للمعاينة فقط.

## إعداد المتجر
عدّل lib/config/app_config.dart:
- storeName: اسم المتجر.
- productsCsvUrl: رابط Google Sheets المنشور بصيغة CSV.
- whatsappNumber: رقم واتساب المتجر بصيغة دولية دون + أو مسافات.

رؤوس أعمدة CSV:
id,category,name,price,imageUrl,isAvailable,description,featured,sortOrder

## الطلب والدفع
يدعم النموذج التوصيل أو الاستلام، وطرق الدفع: جيب، جوالي، حوالة، والدفع عند الاستلام. رقم العملية لا يثبت وصول المبلغ؛ يجب التحقق منه لدى المتجر. رسوم التوصيل الحالية قيمة تجريبية.

## تنزيل APK
افتح Actions ثم Build Android APK. بعد نجاح البناء نزّل Artifact باسم store-app-android-apk وفك ضغطه للحصول على APK.
هذه نسخة أولية للمعاينة وليست جاهزة للتشغيل التجاري قبل ربط بيانات المتجر واختبارها.
