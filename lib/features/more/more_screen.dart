import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/printer_service.dart';
import '../../core/services/backup_service.dart';
import '../wallets/wallets_screen.dart';
import '../debts/debts_screen.dart';
import '../inventory/inventory_screen.dart';
import '../reports/reports_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});
  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final _printer = PrinterService();

  void _go(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('إدارة المحل', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        _item('المحافظ', 'استلم وابعت - ليميت 200 ألف', Icons.account_balance_wallet, () => _go(const WalletsScreen())),
        _item('الأجل', 'زباين عليهم فلوس - سداد وتقفيل', Icons.people, () => _go(const DebtsScreen())),
        _item('المخزون والبضاعة', 'اضافة منتج - باركود - كميات', Icons.inventory_2, () => _go(const InventoryScreen())),
        _item('التقارير والمصاريف', 'مصاريف كل قسم لوحده', Icons.bar_chart, () => _go(const ReportsScreen())),
        const SizedBox(height: 20),
        const Text('أجهزة ونسخ', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        _item('الطابعة 58mm', 'اختيار طابعة بلوتوث والاتصال', Icons.print, () async {
          final paired = await _printer.getPaired();
          if (!mounted) return;
          if (paired.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مفيش طابعة مقترنة - اقرنها من البلوتوث الأول'))); return; }
          final ok = await _printer.connectTo(paired.first);
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'تم الاتصال بـ ${paired.first.name}' : 'فشل الاتصال')));
        }),
        _item('نسخة احتياطية - درايف', 'حفظ حقيقي على جوجل درايف', Icons.cloud_upload, () async { final msg = await BackupService.backupToDrive(context); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg))); }),
        _item('استرجاع من درايف', 'رجّع اخر نسخة من درايف', Icons.cloud_download, () async { final msg = await BackupService.restoreFromDrive(context); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg))); }),
      ]),
    );
  }

  Widget _item(String t, String s, IconData i, VoidCallback onTap) => Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)), child: ListTile(leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.15), borderRadius: BorderRadius.circular(12)), child: Icon(i, color: AppColors.gold)), title: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), subtitle: Text(s, style: const TextStyle(color: Colors.white54, fontSize: 13)), trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white38), onTap: onTap));
}
