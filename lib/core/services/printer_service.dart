import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class PrinterService {
  Future<List<BluetoothInfo>> getPaired() async {
    return await PrintBluetoothThermal.pairedBluetooths;
  }

  Future<bool> connectTo(BluetoothInfo device) async {
    return await PrintBluetoothThermal.connect(macPrinterAddress: device.macAdress);
  }

  Future<bool> get isConnected async => await PrintBluetoothThermal.connectionStatus;

  Future<bool> disconnect() async => await PrintBluetoothThermal.disconnect;

  Future<bool> printReceipt({String? text, List<dynamic>? items, dynamic total}) async {
    final connected = await isConnected;
    if (!connected) return false;

    String out;
    if (text != null) {
      out = text;
    } else if (items != null) {
      final buf = StringBuffer('FAZLAKA PAY\n----------------\n');
      for (final it in items) {
        try {
          final name = (it as dynamic).name ?? it.toString();
          final qty = (it as dynamic).qty ?? 1;
          final price = (it as dynamic).price ?? 0;
          buf.writeln('$name x$qty = $price');
        } catch (_) {
          buf.writeln(it.toString());
        }
      }
      buf.writeln('----------------');
      buf.writeln('Total: $total EGP');
      buf.writeln('\n\n');
      out = buf.toString();
    } else {
      return false;
    }
    return await PrintBluetoothThermal.writeBytes(out.codeUnits);
  }

  Future<bool> printVoucher({
    required String code,
    required dynamic price,
    required dynamic quota,
    required dynamic date,
  }) async {
    final receipt = 'FAZLAKA PAY\n'
        '----------------\n'
        'Code: $code\n'
        'Quota: $quota\n'
        'Price: $price EGP\n'
        'Date: $date\n'
        '----------------\n\n\n';
    return await printReceipt(text: receipt);
  }
}
