import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/printer_service.dart';
import '../inventory/inventory_screen.dart';
import '../wallets/wallets_screen.dart';
import '../reports/reports_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _printer = PrinterService();
  List<BluetoothInfo> _devices = [];
  bool _loading = false;
  bool _connected = false;

  @override
  void initState() { super.initState(); _check(); }
  Future<void> _check() async { final c = await _printer.isConnected; setState(() => _connected = c); }

  Future<void> _getDevices() async {
    setState(() => _loading = true);
    try {
      final d = await _printer.getDevices();
      setState(() { _devices = d; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
    if (mounted) _showDialog();
  }

  void _showDialog() {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: AppColors.card,
      title: const Text('اختر الطابعة', style: TextStyle(color: AppColors.gold)),
      content: _loading
          ? const SizedBox(height: 50, child: Center(child: CircularProgressIndicator(color: AppColors.gold)))
          : _devices.isEmpty
              ? const Text('لا يوجد طابعات - تأكد من البلوتوث', style: TextStyle(color: Colors.white70))
              : SizedBox(width: double.maxFinite, child: ListView.builder(shrinkWrap: true, itemCount: _devices.length, itemBuilder: (_, i) => ListTile(title: Text(_devices[i].name, style: const TextStyle(color: Colors.white)), subtitle: Text(_devices[i].macAdress, style: const TextStyle(color: Colors.white54)), onTap: () async { Navigator.pop(context); final ok = await _printer.connect(_devices[i]); setState(() => _connected = ok); }))),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('اغلاق'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _tile(Icons.inventory, 'المخزون', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()))),
        _tile(Icons.wallet, 'المحافظ', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen()))),
        _tile(Icons.analytics, 'التقارير', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()))),
        const SizedBox(height: 16),
        _tile(Icons.bluetooth, _connected ? 'الطابعة متصلة' : 'البحث عن طابعة', _getDevices),
        if (_connected) _tile(Icons.bluetooth_disabled, 'قطع الطابعة', () async { await _printer.disconnect(); setState(() => _connected = false); }),
        const SizedBox(height: 16),
        _tile(Icons.lock, 'قفل التطبيق', () => Navigator.of(context).popUntil((r) => r.isFirst)),
      ]),
    );
  }

  Widget _tile(IconData ic, String t, VoidCallback onTap) => Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)), child: ListTile(leading: Icon(ic, color: AppColors.goldLight), title: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16), onTap: onTap));
}
