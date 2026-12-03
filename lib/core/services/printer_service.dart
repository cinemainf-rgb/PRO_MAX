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

  Future<bool> printVoucher(String title, String code, String profile, String price) async {
    final receipt = '$title\n'
        '----------------\n'
        'Code: $code\n'
        'Profile: $profile\n'
        'Price: $price EGP\n'
        '----------------\n'
        'FAZLAKA PAY\n\n\n';
    return await printReceipt(receipt);
  }
}
