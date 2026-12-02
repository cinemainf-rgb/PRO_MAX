import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';

class PrinterService {
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;

  Future<List<BluetoothDevice>> getDevices() async => await bluetooth.getBondedDevices();
  Future<bool> connect(BluetoothDevice d) async {
    bool? c = await bluetooth.isConnected;
    if (c == true) return true;
    await bluetooth.connect(d);
    return true;
  }
  Future<void> disconnect() async => await bluetooth.disconnect();

  Future<List<int>> _buildReceipt({required String storeName, required List<Map<String, dynamic>> items, required double total, required String date}) async {
    const paper = PaperSize.mm58;
    final profile = await CapabilityProfile.load();
    final p = Generator(paper, profile);
    List<int> bytes = [];
    bytes += p.text('FAZLAKA PAY', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2, width: PosTextSize.size2));
    bytes += p.text(date, styles: const PosStyles(align: PosAlign.center));
    bytes += p.hr();
    for (var it in items) {
      bytes += p.row([PosColumn(text: '${it['name']} x${it['qty']}', width: 8), PosColumn(text: '${it['price']}', width: 4, styles: const PosStyles(align: PosAlign.right))]);
    }
    bytes += p.hr();
    bytes += p.text('الاجمالي: ${total.toStringAsFixed(0)} ج', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2));
    bytes += p.text('شكرا لزيارتكم', styles: const PosStyles(align: PosAlign.center));
    bytes += p.feed(2);
    bytes += p.cut();
    return bytes;
  }

  Future<List<int>> _buildVoucher({required String code, required int price, required String quota, required String date}) async {
    const paper = PaperSize.mm58;
    final profile = await CapabilityProfile.load();
    final p = Generator(paper, profile);
    List<int> bytes = [];
    bytes += p.text('FAZLAKA PAY', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2, width: PosTextSize.size2));
    bytes += p.text('كارت انترنت', styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += p.hr();
    bytes += p.text('الكود: $code', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2, width: PosTextSize.size2));
    bytes += p.text('السعر: $price ج', styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += p.text('الكوته: $quota', styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += p.text(date, styles: const PosStyles(align: PosAlign.center));
    bytes += p.hr();
    bytes += p.text('اليوزر = الباسورد = الكود', styles: const PosStyles(align: PosAlign.center));
    bytes += p.feed(2);
    bytes += p.cut();
    return bytes;
  }

  Future<void> printReceipt({required List<Map<String, dynamic>> items, required double total, required String date}) async {
    final bytes = await _buildReceipt(storeName: 'FAZLAKA PAY', items: items, total: total, date: date);
    await bluetooth.writeBytes(bytes);
  }

  Future<void> printVoucher({required String code, required int price, required String quota, required String date}) async {
    final bytes = await _buildVoucher(code: code, price: price, quota: quota, date: date);
    await bluetooth.writeBytes(bytes);
  }
}
