const SHEET_ID = 'ضع_معرف_ملف_جوجل_شيتس_هنا';
const SHEET_NAME = 'Orders';

function doPost(e) {
  try {
    const order = JSON.parse(e.postData.contents || '{}');
    const ss = SpreadsheetApp.openById(SHEET_ID);
    let sheet = ss.getSheetByName(SHEET_NAME);
    if (!sheet) {
      sheet = ss.insertSheet(SHEET_NAME);
      sheet.appendRow([
        'reference', 'createdAt', 'customerName', 'customerPhone',
        'address', 'notes', 'itemsJson', 'total'
      ]);
    }
    sheet.appendRow([
      order.reference || '',
      order.createdAt || new Date().toISOString(),
      order.customerName || '',
      order.customerPhone || '',
      order.address || '',
      order.notes || '',
      JSON.stringify(order.items || []),
      Number(order.total || 0)
    ]);
    return ContentService
      .createTextOutput(JSON.stringify({ ok: true }))
      .setMimeType(ContentService.MimeType.JSON);
  } catch (err) {
    return ContentService
      .createTextOutput(JSON.stringify({ ok: false, error: String(err) }))
      .setMimeType(ContentService.MimeType.JSON);
  }
}
