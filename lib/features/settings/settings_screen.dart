import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/printer_service.dart'; // ✅ الاستدعاء اللي كان ناقص
import '../wallets/wallets_screen.dart';
import '../inventory/inventory_screen.dart';
import '../reports/reports_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isConnecting = false;

  void _showPrinterDialog() async {
    setState(() => _isConnecting = true);
    List<Map<String, dynamic>> devices = await PrinterService.getDevices();
    setState(() => _isConnecting = false);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('اختر الطابعة', style: TextStyle(color: AppColors.gold)),
        content: SizedBox(
          width: double.maxFinite,
          child: devices.isEmpty 
            ? const Text('لا يوجد طابعات متاحة', style: TextStyle(color: Colors.white54))
            : ListView.builder(
                shrinkWrap: true,
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  final device = devices[index];
                  return ListTile(
                    leading: const Icon(Icons.print, color: AppColors.goldLight),
                    title: Text(device['name'], style: const TextStyle(color: Colors.white)),
                    onTap: () async {
                      bool ok = await PrinterService.connect(device['id']);
                      if (context.mounted) Navigator.pop(context);
                      if (ok) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الاتصال بالطابعة ✅'), backgroundColor: AppColors.success));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل الاتصال ❌'), backgroundColor: AppColors.error));
                      }
                    },
                  );
                },
              ),
        ),
      ),
    );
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
          _buildTile(Icons.account_balance_wallet, 'المحافظ والخزنة', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen()))),
          _buildTile(Icons.inventory, 'إدارة المخزون', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()))),
          _buildTile(Icons.analytics, 'التقارير والأرباح', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()))),
          
          const SizedBox(height: 24),
          _buildSectionTitle('الطابعة'),
          _isConnecting 
            ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
            : _buildTile(Icons.print, 'البحث عن طابعة بلوتوث', _showPrinterDialog),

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
    return Padding(padding: const EdgeInsets.only(bottom: 8, right: 8), child: Text(title, style: const TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.bold)));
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
}
