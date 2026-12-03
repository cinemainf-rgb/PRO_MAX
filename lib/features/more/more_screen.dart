import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/printer_service.dart';
import '../../core/services/backup_service.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});
  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final _printer = PrinterService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _item('الطابعة', 'اتصال 58mm بلوتوث', Icons.print, () async { await _printer.connect(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الاتصال'))); }),
        _item('نسخة احتياطية - جوجل درايف', 'حفظ حقيقي على درايف', Icons.cloud_upload, () async { final msg = await BackupService.backupToDrive(context); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg))); }),
        _item('استرجاع من درايف', 'رجّع اخر نسخة', Icons.cloud_download, () async { final msg = await BackupService.restoreFromDrive(context); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg))); }),
      ]),
    );
  }

  Widget _item(String t, String s, IconData i, VoidCallback onTap) => Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)), child: ListTile(leading: Icon(i, color: AppColors.gold), title: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: Text(s, style: const TextStyle(color: Colors.white54)), onTap: onTap));
}
