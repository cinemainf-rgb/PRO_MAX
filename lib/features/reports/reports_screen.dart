import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);
    final sales = DbService.getSales();
    
    // حساب الإجماليات
    double totalSales = sales.fold(0.0, (sum, sale) => sum + sale.total);
    double cash = DbService.getCash();
    double wallets = DbService.walletsBalance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('التقارير والأرباح')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // إجمالي المبيعات
          _buildReportCard(
            title: 'إجمالي المبيعات (كل الفواتير)',
            value: formatter.format(totalSales),
            icon: Icons.trending_up,
            color: AppColors.success,
          ),
          const SizedBox(height: 12),
          
          // الأرصدة الحالية
          const Text('الأرصدة الحالية', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildReportCard(
            title: 'الخزنة (الكاش)',
            value: formatter.format(cash),
            icon: Icons.money,
            color: AppColors.goldLight,
          ),
          const SizedBox(height: 12),
          _buildReportCard(
            title: 'المحافظ الإلكترونية',
            value: formatter.format(wallets),
            icon: Icons.phone_android,
            color: Colors.blueAccent,
          ),
          
          const SizedBox(height: 24),
          const Text('آخر الفواتير', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          
          if (sales.isEmpty) 
            const Center(child: Text('لا يوجد مبيعات بعد', style: TextStyle(color: Colors.white54)))
          else
            ...sales.take(10).map((sale) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.receipt, color: AppColors.goldLight),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('فاتورة #${sale.id.substring(sale.id.length - 5)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text('${sale.date} - ${sale.time}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(formatter.format(sale.total), style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                ],
              ),
            )),
        ],
      ),
    );
  }

  Widget _buildReportCard({required String title, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16))),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
