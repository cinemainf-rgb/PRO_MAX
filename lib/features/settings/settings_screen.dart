// ضيف الاستيراد ده فوق
import '../wallets/wallets_screen.dart';
import '../reports/reports_screen.dart';

// وجوه الـ build، غير الأزرار دي:
_buildTile(Icons.account_balance_wallet, 'المحافظ والخزنة', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen()))),
_buildTile(Icons.analytics, 'التقارير والأرباح', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()))),
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../inventory/inventory_screen.dart';
import '../wallets/wallets_screen.dart'; // هنعملها بعدين
import '../reports/reports_screen.dart'; // هنعملها بعدين

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المزيد والإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('العمليات'),
          _buildTile(Icons.inventory, 'إدارة المخزون', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()))),
          _buildTile(Icons.account_balance_wallet, 'المحافظ والخزنة', () {}),
          _buildTile(Icons.analytics, 'التقارير والأرباح', () {}),
          
          const SizedBox(height: 24),
          _buildSectionTitle('الطابعة'),
          _buildTile(Icons.print, 'إعداد طابعة البلوتوث', () {
            _showPrinterDialog(context);
          }),

          const SizedBox(height: 24),
          _buildSectionTitle('النسخ الاحتياطي'),
          _buildTile(Icons.cloud_upload, 'رفع نسخة على Google Drive', () {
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

  void _showPrinterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('طابعة البلوتوث', style: TextStyle(color: AppColors.gold)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.gold),
            SizedBox(height: 16),
            Text('جاري البحث عن طابعات...', style: TextStyle(color: Colors.white)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق', style: TextStyle(color: Colors.white54))),
        ],
      ),
    );
  }
}
