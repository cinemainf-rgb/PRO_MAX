import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);
    final sales = DbService.getSales();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todaySales = sales.where((s) => s.date == today).toList();
    final todayTotal = todaySales.fold(0.0, (s, x) => s + x.total);
    final allTotal = sales.fold(0.0, (s, x) => s + x.total);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('التقارير')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _card('مبيعات اليوم', fmt.format(todayTotal), '${todaySales.length} فاتورة'),
        _card('اجمالي المبيعات', fmt.format(allTotal), '${sales.length} فاتورة'),
        _card('كاش الخزنة', fmt.format(DbService.getCash()), 'متاح'),
        _card('قيمة المخزون', fmt.format(DbService.inventoryValue), 'بسعر الشراء'),
      ]),
    );
  }

  Widget _card(String t, String v, String s) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(color: Colors.white70)), const SizedBox(height: 6), Text(v, style: const TextStyle(color: AppColors.gold, fontSize: 26, fontWeight: FontWeight.bold)), Text(s, style: const TextStyle(color: Colors.white54))]));
}
