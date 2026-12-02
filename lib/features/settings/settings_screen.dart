import 'package:flutter/material.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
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
  final PrinterService _printerService = PrinterService();
  
  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _connectedDevice;
  bool _isLoading = false;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    bool? isConnected = await _printerService.bluetooth.isConnected;
    setState(() {
      _isConnected = isConnected ?? false;
    });
  }

  Future<void> _getDevices() async {
    setState(() => _isLoading = true);
    try {
      List<BluetoothDevice> devices = await _printerService.getDevices();
      setState(() {
        _devices = devices;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في جلب الطابعات: $e'), backgroundColor: AppColors.error));
    }
  }

  Future<void> _connectToPrinter(BluetoothDevice device) async {
    setState(() => _isLoading = true);
    bool connected = await _printerService.connect(device);
    setState(() {
      _isConnected = connected;
      _connectedDevice = connected ? device : null;
      _isLoading = false;
    });
    if (connected) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الاتصال بالطابعة بنجاح ✅'), backgroundColor: AppColors.success));
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل الاتصال بالطابعة'), backgroundColor: AppColors.error));
    }
  }

  Future<void> _disconnectPrinter() async {
    await _printerService.disconnect();
    setState(() {
      _isConnected = false;
      _connectedDevice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المزيد والإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('العمليات الأساسية'),
          _buildTile(Icons.inventory, 'إدارة المخزون', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()))),
          _buildTile(Icons.account_balance_wallet, 'المحافظ والخزنة', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen()))),
          _buildTile(Icons.analytics, 'التقارير والأرباح', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()))),
          
          const SizedBox(height: 24),
          _buildSectionTitle('إعدادات الطابعة الحرارية'),
          
          if (_isConnected)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.success)),
              child: Row(
                children: [
                  const Icon(Icons.print, color: AppColors.success),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('الطابعة متصلة وجاهزة للطباعة', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold))),
                  TextButton(onPressed: _disconnectPrinter, child: const Text('قطع الاتصال', style: TextStyle(color: AppColors.error))),
                ],
              ),
            )
          else
            _buildTile(Icons.bluetooth_searching, 'البحث عن طابعة', () {
              _getDevices();
              _showDevicesDialog();
            }),

          const SizedBox(height: 24),
          _buildSectionTitle('النسخ الاحتياطي (Google Drive)'),
          _buildTile(Icons.cloud_upload, 'رفع نسخة على جوجل درايف', () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('جاري تحضير النسخة...'), backgroundColor: AppColors.primary));
          }),
          _buildTile(Icons.cloud_download, 'استعادة نسخة', () {}),

          const SizedBox(height: 24),
          _buildSectionTitle('الأمان'),
          _buildTile(Icons.lock, 'قفل التطبيق الآن', () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 8),
      child: Text(title, style: const TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: AppColors.goldLight),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showDevicesDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              title: const Text('اختر الطابعة', style: TextStyle(color: AppColors.gold)),
              content: _isLoading 
                ? const SizedBox(height: 50, child: Center(child: CircularProgressIndicator(color: AppColors.gold)))
                : _devices.isEmpty 
                  ? const Text('لم يتم العثور على طابعات، تأكد من تشغيل البلوتوث والاقتران.', style: TextStyle(color: Colors.white70))
                  : SizedBox(
                      width: double.maxFinite,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _devices.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(_devices[index].name ?? 'Unknown', style: const TextStyle(color: Colors.white)),
                            onTap: () {
                              Navigator.pop(context);
                              _connectToPrinter(_devices[index]);
                            },
                          );
                        },
                      ),
                    ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق', style: TextStyle(color: Colors.white54))),
              ],
            );
          }
        );
      },
    );
  }
}
