import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);
    double cash = DbService.getCash();
    final wallets = DbService.getWallets();
    double walletsTotal = wallets.fold(0.0, (sum, w) => sum + w.balance);
    double totalAssets = cash + walletsTotal;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الرئيسية')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // كارت إجمالي الأصول
            Container(
              width: double.infinity, padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF164A45), AppColors.card]), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withOpacity(0.3))),
              child: Column(
                children: [
                  const Text('إجمالي الأصول', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(formatter.format(totalAssets), style: const TextStyle(color: AppColors.goldLight, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('كاش: ${formatter.format(cash)}', style: const TextStyle(color: Colors.white)),
                      Text('محافظ: ${formatter.format(walletsTotal)}', style: const TextStyle(color: Colors.white)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // عرض المحافظ
            const Align(alignment: Alignment.centerRight, child: Text('المحافظ المتاحة', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold))),
            const SizedBox(height: 12),
            if (wallets.isEmpty)
              const Text('لا يوجد محافظ مضافة', style: TextStyle(color: Colors.white54))
            else
              ...wallets.map((w) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet, color: AppColors.gold),
                    const SizedBox(width: 12),
                    Expanded(child: Text(w.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    Text(formatter.format(w.balance), style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold)),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }
}
