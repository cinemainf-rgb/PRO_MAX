import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import '../../data/models/sale_item.dart';

class PrinterService {
  Future<bool> connect() async {
    final paired = await PrintBluetoothThermal.pairedBluetooths;
    if (paired.isEmpty) return false;
    return await PrintBluetoothThermal.connect(macPrinterAddress: paired.first.macAddress);
  }

  Future<void> printReceipt({required List<SaleItem> items, required double total}) async {
    final profile = await CapabilityProfile.load();
    final gen = Generator(PaperSize.mm58, profile);
    List<int> bytes = [];
    bytes += gen.text('FAZLAKA PAY', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2, width: PosTextSize.size2));
    bytes += gen.hr();
    for (var i in items) { bytes += gen.row([PosColumn(text: i.name, width: 6), PosColumn(text: '${i.qty} x ${i.price}', width: 3, styles: const PosStyles(align: PosAlign.right)), PosColumn(text: '${i.price * i.qty}', width: 3, styles: const PosStyles(align: PosAlign.right))]); }
    bytes += gen.hr();
    bytes += gen.text('الاجمالي: $total ج', styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += gen.text('شكرا لزيارتك', styles: const PosStyles(align: PosAlign.center));
    bytes += gen.feed(2);
    bytes += gen.cut();
    await PrintBluetoothThermal.writeBytes(bytes);
  }

  Future<void> printVoucher({required String code, required int price, required String quota, required String date}) async {
    final profile = await CapabilityProfile.load();
    final gen = Generator(PaperSize.mm58, profile);
    List<int> bytes = [];
    bytes += gen.text('FAZLAKA PAY', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2, width: PosTextSize.size2));
    bytes += gen.text('كارت $price ج - $quota', styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += gen.hr();
    bytes += gen.text('الكود', styles: const PosStyles(align: PosAlign.center));
    bytes += gen.text(code, styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2, width: PosTextSize.size2));
    bytes += gen.text('اليوزر = الباسورد = الكود', styles: const PosStyles(align: PosAlign.center));
    bytes += gen.text(date, styles: const PosStyles(align: PosAlign.center));
    bytes += gen.feed(2);
    bytes += gen.cut();
    await PrintBluetoothThermal.writeBytes(bytes);
  }
}
