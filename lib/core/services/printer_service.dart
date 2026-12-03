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

  Future<bool> printReceipt(String text) async {
    final connected = await isConnected;
    if (!connected) return false;
    return await PrintBluetoothThermal.writeBytes(text.codeUnits);
  }

  Future<bool> printVoucher({
    required String code,
    required double price,
    required String quota,
    required String date,
  }) async {
    final receipt = 'FAZLAKA PAY\n'
        '----------------\n'
        'Code: $code\n'
        'Quota: $quota\n'
        'Price: ${price.toStringAsFixed(0)} EGP\n'
        'Date: $date\n'
        '----------------\n\n\n';
    return await printReceipt(receipt);
  }
}
