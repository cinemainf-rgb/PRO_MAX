class PrinterService {
  static bool _isConnected = false;
  static String? _connectedDeviceName;

  // محاكاة جلب الأجهزة (عشان البناء ينجح)
  static Future<List<Map<String, dynamic>>> getDevices() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      {'name': 'طابعة حرارية 1', 'id': 'BT-01'},
      {'name': 'طابعة كاشير 2', 'id': 'BT-02'},
    ];
  }

  // محاكاة الاتصال
  static Future<bool> connect(String deviceId) async {
    await Future.delayed(const Duration(seconds: 1));
    _isConnected = true;
    _connectedDeviceName = deviceId;
    return true;
  }

  // محاكاة الطباعة
  static Future<bool> printReceipt({
    required String storeName,
    required List<Map<String, dynamic>> items,
    required double total,
    required String date,
  }) async {
    if (!_isConnected) return false;
    
    // هنا بيتطبع الكلام في اللوج (للتأكد إن الفاتورة وصلت)
    print('========== فاتورة ==========');
    print('المتجر: $storeName');
    print('التاريخ: $date');
    for (var item in items) {
      print('${item['name']} x${item['qty']} = ${item['price']}');
    }
    print('الإجمالي: $total ج');
    print('============================');
    
    return true;
  }
}
