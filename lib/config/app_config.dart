class AppConfig {
  AppConfig._();

  // رابط Google Sheets المنشور بصيغة CSV.
  static const String productsCsvUrl =
      'https://docs.google.com/spreadsheets/d/YOUR_SHEET_ID/export?format=csv';

  // رقم واتساب المتجر بصيغة دولية دون علامة +.
  static const String whatsappNumber = '967777000000';

  // اختياري: رابط نشر Google Apps Script لتسجيل الطلبات.
  static const String ordersScriptUrl = '';

  static const String storeName = 'متجر صنعاء';
  static const String currency = 'ريال';
}
