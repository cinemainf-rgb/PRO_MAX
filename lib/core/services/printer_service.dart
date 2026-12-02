import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';

class PrinterService {
  Future<List<BluetoothInfo>> getDevices() async => await PrintBluetoothThermal.pairedBluetooths;

  Future<bool> connect(BluetoothInfo d) async {
    final ok = await PrintBluetoothThermal.connect(macPrinterAddress: d.macAdress);
    return ok;
  }

  Future<void> disconnect() async => await PrintBluetoothThermal.disconnect();
  Future<bool> get isConnected async => await PrintBluetoothThermal.connectionStatus;

  Future<List<int>> _buildReceipt({required List<Map<String, dynamic>> items, required double total, required String date}) async {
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
    final bytes = await _buildReceipt(items: items, total: total, date: date);
    await PrintBluetoothThermal.writeBytes(bytes);
  }

  Future<void> printVoucher({required String code, required int price, required String quota, required String date}) async {
    final bytes = await _buildVoucher(code: code, price: price, quota: quota, date: date);
    await PrintBluetoothThermal.writeBytes(bytes);
  }
}
