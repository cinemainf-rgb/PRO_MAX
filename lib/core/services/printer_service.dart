class PrinterService {
  static bool _isConnected = true; // متصل افتراضياً للمحاكاة

  static Future<List<Map<String, dynamic>>> getDevices() async {
    return [{'name': 'طابعة حرارية', 'id': '1'}];
  }

  static Future<bool> connect(String deviceId) async {
    _isConnected = true;
    return true;
  }

  // دالة طباعة الكارت
  static Future<void> printNetCard({
    required String username,
    required String password,
    required String duration,
    required double price,
  }) async {
    if (!_isConnected) return;
    // هنا كود الطباعة الحقيقي (هيتم وضعه لاحقاً)
    print('=== طباعة كارت ===');
    print('User: $username');
    print('Pass: $password');
    print('Duration: $duration');
    print('Price: $price');
  }
}
