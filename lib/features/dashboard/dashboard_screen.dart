import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/wallet_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _fmt = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);

  double _shopSales(String month) => DbService.getSales().where((s) => s.date.startsWith(month) && !s.items.any((i) => i.productId.startsWith('VOUCHER'))).fold(0.0, (s, x) => s + x.total);
  double _networkSales(String month) => DbService.getSales().where((s) => s.date.startsWith(month) && s.items.any((i) => i.productId.startsWith('VOUCHER'))).fold(0.0, (s, x) => s + x.total);
  double _shopProfit(String month) => _shopSales(month) - DbService.getSales().where((s) => s.date.startsWith(month)).fold(0.0, (s, x) => s + 0);

  @override
  Widget build(BuildContext context) {
    final month = DbService.currentMonthKey;
    final cash = DbService.getCash();
    final wallets = DbService.walletsBalance;
    final inv = DbService.inventoryValue;
    final total = DbService.totalAssets;
    final netSales = _networkSales(month);
    final shopSales = _shopSales(month);
    final walletProfit = WalletService.monthlyProfit;
    final netExp = DbService.expensesOf('NETWORK', month);
    final walletExp = DbService.expensesOf('WALLET', month);
    final shopExp = DbService.expensesOf('SHOP', month);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('لوحة التحكم')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.gold, AppColors.goldDark]), borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('اجمالي الاصول', style: TextStyle(color: Colors.white70)), Text(_fmt.format(total), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold))])),
        const SizedBox(height: 12),
        _row('كاش الدرج', cash),
        _row('المحافظ', wallets),
        _row('البضاعة في المخزن', inv),
        const SizedBox(height: 12),
        const Text('ارباح الشهر - كل قسم لوحده', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        _card('شبكة - مبيعات', netSales, 'مصاريف: ${_fmt.format(netExp)} - صافي: ${_fmt.format(netSales - netExp)}'),
        _card('محافظ - عمولات', walletProfit, 'مصاريف: ${_fmt.format(walletExp)} - صافي: ${_fmt.format(walletProfit - walletExp)}'),
        _card('محل - مبيعات', shopSales, 'مصاريف: ${_fmt.format(shopExp)}'),
        const SizedBox(height: 8),
        const Text('مخزونك بيرحّل من شهر لشهر، والكاش بيرحّل. ليميت المحافظ بيرجع صفر اول الشهر.', style: TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    );
  }

  Widget _row(String t, double v) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(t, style: const TextStyle(color: Colors.white)), Text(_fmt.format(v), style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold))]));
  Widget _card(String t, double v, String sub) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(_fmt.format(v), style: const TextStyle(color: AppColors.goldLight, fontSize: 22, fontWeight: FontWeight.bold)), Text(sub, style: const TextStyle(color: Colors.white54))]));
}
