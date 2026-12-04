import 'dart:async';
import 'package:flutter_thermal_printer/flutter_thermal_printer.dart';
import 'package:flutter_thermal_printer/utils/printer.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

class PrinterService {
  static final FlutterThermalPrinter _thermal = FlutterThermalPrinter.instance;
  static Printer? _connectedPrinter;

  static bool get isConnected => _connectedPrinter != null;

  // جلب طابعات البلوتوث - الطريقة الصحيحة للإصدار الجديد
  static Future<List<Printer>> getDevices() async {
    final completer = Completer<List<Printer>>();
    late StreamSubscription<List<Printer>> sub;

    // اسمع للـ stream الأول قبل ما تعمل scan
    sub = _thermal.devicesStream.listen((printers) {
      if (!completer.isCompleted) {
        completer.complete(printers);
      }
    });

    try {
      await _thermal.getPrinters(
        connectionTypes: [ConnectionType.BLE, ConnectionType.USB],
      );
      // استنى لحد 4 ثواني وجيب أول ليستة توصل
      return await completer.future.timeout(
        const Duration(seconds: 4),
        onTimeout: () => <Printer>[],
      );
    } catch (e) {
      return [];
    } finally {
      await sub.cancel();
    }
  }

  // الاتصال بالطابعة
  static Future<bool> connect(Printer printer) async {
    try {
      final connected = await _thermal.connect(printer);
      if (connected) {
        _connectedPrinter = printer;
      }
      return connected;
    } catch (e) {
      return false;
    }
  }

  // دالة الطباعة (باستخدام ESC/POS)
  static Future<bool> printNetCard({
    required String username,
    required String password,
    required String duration,
    required double price,
  }) async {
    if (_connectedPrinter == null) return false;

    try {
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm58, profile);

      List<int> bytes = [];

      bytes += generator.text('FAZLAKA MASTER',
          styles: const PosStyles(
            align: PosAlign.center,
            bold: true,
            height: PosTextSize.size2,
            width: PosTextSize.size2,
          ));
      bytes += generator.text('كارت شبكة',
          styles: const PosStyles(align: PosAlign.center));
      bytes += generator.hr();
      bytes += generator.text('اليوزر: $username');
      bytes += generator.text('الباسورد: ${password.isEmpty ? "بدون" : password}');
      bytes += generator.text('المدة: $duration');
      bytes += generator.text('السعر: ${price.toInt()} ج');
      bytes += generator.hr();
      bytes += generator.text('شكراً لاستخدامك خدمتنا',
          styles: const PosStyles(align: PosAlign.center));
      bytes += generator.feed(2);
      bytes += generator.cut();

      // التصحيح هنا: printData بترجع void في 2.3.0
      // لو وصلنا هنا من غير exception يبقى الطباعة نجحت
      await _thermal.printData(_connectedPrinter!, bytes);
      return true;
    } catch (e) {
      return false;
    }
  }
}
