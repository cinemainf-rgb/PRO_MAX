import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:esc_pos_utils/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:intl/intl.dart';

class PrinterService {
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;

  // جلب الطابعات المتصلة
  Future<List<BluetoothDevice>> getDevices() async {
    return await bluetooth.getBondedDevices();
  }

  // الاتصال بالطابعة
  Future<bool> connect(BluetoothDevice device) async {
    bool? isConnected = await bluetooth.isConnected;
    if (isConnected == false) {
      await bluetooth.connect(device);
      return true;
    }
    return true;
  }

  // فصل الاتصال
  Future<void> disconnect() async {
    await bluetooth.disconnect();
  }

  // طباعة الفاتورة
  Future<void> printReceipt({
    required String storeName,
    required List<Map<String, dynamic>> items,
    required double total,
    required String date,
  }) async {
    bool? isConnected = await bluetooth.isConnected;
    if (isConnected != true) return; // لازم تكون متصل أولاً

    const PaperSize paper = PaperSize.mm80; // أو mm58 حسب طابعتك
    final profile = await CapabilityProfile.load();
    final printer = NetworkPrinter(paper, profile);

    // بدء الطباعة
    printer.text('==============================',
        styles: const PosStyles(align: PosAlign.center));
    printer.text(storeName,
        styles: const PosStyles(
            align: PosAlign.center,
            bold: true,
            height: PosTextSize.size2,
            width: PosTextSize.size2));
    printer.text('==============================',
        styles: const PosStyles(align: PosAlign.center));
    printer.text('التاريخ: $date',
        styles: const PosStyles(align: PosAlign.right, bold: true));
    printer.text('------------------------------',
        styles: const PosStyles(align: PosAlign.center));

    // طباعة العناصر
    for (var item in items) {
      printer.text('${item['name']} x${item['qty']}',
          styles: const PosStyles(align: PosAlign.right));
      printer.text('${item['price']} ج',
          styles: const PosStyles(align: PosAlign.right));
    }

    printer.text('------------------------------',
        styles: const PosStyles(align: PosAlign.center));
    printer.text('الإجمالي: ${total.toStringAsFixed(0)} ج',
        styles: const PosStyles(
            align: PosAlign.right, bold: true, height: PosTextSize.size2));
    printer.text('==============================',
        styles: const PosStyles(align: PosAlign.center));
    printer.text('شكراً لزيارتكم!',
        styles: const PosStyles(align: PosAlign.center));
    printer.feed(2);
    printer.cut();
  }
}
