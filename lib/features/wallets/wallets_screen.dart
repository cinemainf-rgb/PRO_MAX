import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/wallet_service.dart';
import '../../data/models/wallet.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});
  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  final _fmt = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);
  void _reload() => setState(() {});

  Future<void> _addWallet() async {
    final n = TextEditingController();
    final b = TextEditingController();
    await showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: AppColors.card, title: const Text('محفظة جديدة', style: TextStyle(color: AppColors.gold)), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: n, decoration: const InputDecoration(labelText: 'الاسم')), TextField(controller: b, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الرصيد'))]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('الغاء')), ElevatedButton(onPressed: () async { await DbService.addWallet(Wallet(id: DateTime.now().millisecondsSinceEpoch.toString(), name: n.text, type: 'wallet', phone: '', balance: double.tryParse(b.text) ?? 0, limit: 0, used: 0, monthKey: '')); if (context.mounted) Navigator.pop(context); _reload(); }, child: const Text('حفظ'))]));
  }

  Future<void> _doTx(Wallet w, String type) async {
    final amountC = TextEditingController();
    final commC = TextEditingController(text: '0');
    await showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: AppColors.card, title: Text(type == 'IN' ? 'استلم - ${w.name}' : 'ابعت - ${w.name}', style: const TextStyle(color: AppColors.gold)), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: amountC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')), TextField(controller: commC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمولة'))]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('الغاء')), ElevatedButton(onPressed: () async {
      final amount = double.tryParse(amountC.text) ?? 0;
      final comm = double.tryParse(commC.text) ?? 0;
      String? err;
      if (type == 'IN') err = await WalletService.doIncoming(wallet: w, amount: amount, commission: comm);
      else err = await WalletService.doOutgoing(wallet: w, amount: amount, commission: comm);
      if (context.mounted) Navigator.pop(context);
      if (err != null && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: AppColors.error));
      else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم')));
      _reload();
    }, child: const Text('تنفيذ'))]));
  }

  @override
  Widget build(BuildContext context) {
    final list = DbService.getWallets();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المحافظ')),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.gold, onPressed: _addWallet, child: const Icon(Icons.add, color: AppColors.background)),
      body: Column(children: [
        Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(20), width: double.infinity, decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('كاش الدرج: ${_fmt.format(DbService.getCash())}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('اجمالي المحافظ: ${_fmt.format(DbService.walletsBalance)}', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('صادر الشهر: ${_fmt.format(WalletService.monthlyOutTotal)} / 200000', style: const TextStyle(color: Colors.white70)),
          Text('متبقي: ${_fmt.format(WalletService.monthlyOutRemaining)}', style: const TextStyle(color: Colors.white70)),
          Text('ارباح المحافظ الشهر: ${_fmt.format(WalletService.monthlyProfit)}', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
        ])),
        Expanded(child: list.isEmpty ? const Center(child: Text('لا يوجد محافظ', style: TextStyle(color: Colors.white54))) : ListView.builder(itemCount: list.length, itemBuilder: (_, i) {
          final w = list[i];
          return Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)), child: ListTile(title: Text(w.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: Text(_fmt.format(w.balance), style: const TextStyle(color: AppColors.gold)), trailing: Row(mainAxisSize: MainAxisSize.min, children: [TextButton(onPressed: () => _doTx(w, 'IN'), child: const Text('استلم')), TextButton(onPressed: () => _doTx(w, 'OUT'), child: const Text('ابعت'))])));
        })),
      ]),
    );
  }
}
