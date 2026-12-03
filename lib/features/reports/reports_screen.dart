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
    final operations = DbService.getOperations();

    // 1. حساب أرباح كل قسم لوحده
    double walletProfit = 0;
    double networkProfit = 0;
    double stockProfit = 0;
    double totalExpenses = 0;

    for (var op in operations) {
      if (op.section == 'WALLET') {
        walletProfit += op.fee;
      } else if (op.section == 'NETWORK') {
        networkProfit += op.fee;
      } else if (op.section == 'STOCK') {
        stockProfit += op.fee;
      } else if (op.section == 'EXPENSE') {
        totalExpenses += op.amount;
      }
    }

    double totalProfits = walletProfit + networkProfit + stockProfit;
    double netIncome = totalProfits - totalExpenses;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('التقارير والأرباح')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // كارت صافي الدخل
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF164A45), AppColors.card]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                const Text('صافي الدخل (الأرباح - المصروفات)', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Text(formatter.format(netIncome), style: const TextStyle(color: AppColors.goldLight, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat('إجمالي الأرباح', totalProfits, AppColors.success),
                    _buildStat('إجمالي المصروفات', totalExpenses, AppColors.error),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // تفصيل أرباح الأقسام
          const Text('أرباح الأقسام المستقلة', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildSectionCard('أرباح المحافظ', walletProfit, Icons.account_balance_wallet, Colors.blueAccent),
          _buildSectionCard('أرباح الشبكة (الكروت)', networkProfit, Icons.router, Colors.orangeAccent),
          _buildSectionCard('أرباح المخزون (المبيعات)', stockProfit, Icons.inventory_2, Colors.greenAccent),
          
          const SizedBox(height: 24),
          const Text('الأصول الحالية', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    const Text('الخزنة (كاش)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    Text(formatter.format(DbService.getCash()), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
                Column(
                  children: [
                    const Text('المحافظ', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    Text(formatter.format(DbService.getWallets().fold(0.0, (sum, w) => sum + w.balance)), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStat(String title, double value, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        Text(NumberFormat.currency(symbol: 'ج', decimalDigits: 0).format(value), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildSectionCard(String title, double value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
          Text(NumberFormat.currency(symbol: 'ج', decimalDigits: 0).format(value), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
}
