import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../inventory/inventory_screen.dart';
import '../pos/pos_screen.dart';
import '../wallets/wallets_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _fmt = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final cash = DbService.getCash();
    final wallets = DbService.walletsBalance;
    final inv = DbService.inventoryValue;
    final total = DbService.totalAssets;
    final sales = DbService.getSales();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('FAZLAKA PAY')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold.withOpacity(0.3))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('اجمالي الاصول', style: TextStyle(color: Colors.white70)),
              Text(_fmt.format(total), style: const TextStyle(color: AppColors.goldLight, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _row('كاش', cash),
              _row('محافظ', wallets),
              _row('مخزون', inv),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _btn(Icons.add, 'بيع سريع', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PosScreen())))),
            const SizedBox(width: 12),
            Expanded(child: _btn(Icons.inventory, 'مخزون', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen())))),
            const SizedBox(width: 12),
            Expanded(child: _btn(Icons.wallet, 'محافظ', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen())))),
          ]),
          const SizedBox(height: 16),
          const Text('اخر المبيعات', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          if (sales.isEmpty) const Text('لا يوجد مبيعات', style: TextStyle(color: Colors.white54)),
          ...sales.reversed.take(10).map((s) => ListTile(
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text('${s.total.toStringAsFixed(0)} ج - ${s.payMethod}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text('${s.date} ${s.time}', style: const TextStyle(color: Colors.white54)),
          )),
        ],
      ),
    );
  }

  Widget _row(String l, double v) => Padding(padding: const EdgeInsets.only(top: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: const TextStyle(color: Colors.white70)), Text(_fmt.format(v), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]));

  Widget _btn(IconData ic, String t, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Container(padding: const EdgeInsets.symmetric(vertical: 16), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)), child: Column(children: [Icon(ic, color: AppColors.gold), const SizedBox(height: 6), Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))])),
  );
}
