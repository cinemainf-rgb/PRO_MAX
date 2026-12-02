import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../data/models/wallet.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});
  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  final _fmt = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);
  void _reload() => setState(() {});

  Future<void> _add() async {
    final n = TextEditingController();
    final b = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('محفظة جديدة', style: TextStyle(color: AppColors.gold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: n, decoration: const InputDecoration(labelText: 'الاسم')),
          TextField(controller: b, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الرصيد')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('الغاء')),
          ElevatedButton(onPressed: () async {
            await DbService.addWallet(Wallet(id: DateTime.now().millisecondsSinceEpoch.toString(), name: n.text, type: 'wallet', phone: '', balance: double.tryParse(b.text) ?? 0, limit: 0, used: 0, monthKey: ''));
            if (context.mounted) Navigator.pop(context);
            _reload();
          }, child: const Text('حفظ')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = DbService.getWallets();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المحافظ والخزنة')),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.gold, onPressed: _add, child: const Icon(Icons.add, color: AppColors.background)),
      body: Column(children: [
        Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(20), width: double.infinity, decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('كاش الخزنة', style: TextStyle(color: Colors.white70)),
          Text(_fmt.format(DbService.getCash()), style: const TextStyle(color: AppColors.goldLight, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('اجمالي المحافظ', style: TextStyle(color: Colors.white70)),
          Text(_fmt.format(DbService.walletsBalance), style: const TextStyle(color: AppColors.goldLight, fontSize: 26, fontWeight: FontWeight.bold)),
        ])),
        Expanded(child: list.isEmpty ? const Center(child: Text('لا يوجد محافظ', style: TextStyle(color: Colors.white54))) : ListView.builder(itemCount: list.length, itemBuilder: (_, i) {
          final w = list[i];
          return ListTile(title: Text(w.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text(_fmt.format(w.balance), style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.delete, color: AppColors.error), onPressed: () async { await DbService.deleteWallet(w.id); _reload(); })]));
        })),
      ]),
    );
  }
}
