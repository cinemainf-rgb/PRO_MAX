import 'package:flutter_thermal_printer/flutter_thermal_printer.dart';

class PrinterService {
  static final FlutterThermalPrinter _printer = FlutterThermalPrinter.instance;
  static bool _isConnected = false;

  static bool get isConnected => _isConnected;

  // جلب طابعات البلوتوث
  static Future<List<Map<String, dynamic>>> getDevices() async {
    try {
      return await _printer.getDevices();
    } catch (e) {
      return [];
    }
  }

  // الاتصال بالطابعة
  static Future<bool> connect(String deviceId) async {
    try {
      await _printer.connect(deviceId);
      _isConnected = true;
      return true;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  // طباعة كارت النت
  static Future<bool> printNetCard({
    required String username,
    required String password,
    required String duration,
    required double price,
  }) async {
    if (!_isConnected) return false;
    try {
      await _printer.printCustom("FAZLAKA MASTER", 1, 2);
      await _printer.printNewLine();
      await _printer.printCustom("كارت شبكة", 1, 1);
      await _printer.printNewLine();
      await _printer.printCustom("اليوزر: $username", 1, 1);
      await _printer.printCustom("الباسورد: ${password.isEmpty ? "بدون" : password}", 1, 1);
      await _printer.printCustom("المدة: $duration", 1, 1);
      await _printer.printCustom("السعر: ${price.toInt()} ج", 1, 1);
      await _printer.printNewLine();
      await _printer.printCustom("شكراً لاستخدامك خدمتنا", 1, 1);
      await _printer.printNewLine();
      await _printer.printNewLine();
      return true;
    } catch (e) {
      return false;
    }
  }
}
