import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../data/models/debt.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});
  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  final _fmt = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);

  Future<void> _addDebt() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final total = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('آجل جديد', style: TextStyle(color: AppColors.gold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الزبون')),
            TextField(controller: phone, decoration: const InputDecoration(labelText: 'رقم التليفون')),
            TextField(controller: total, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('الغاء')),
          ElevatedButton(
            onPressed: () async {
              await DbService.addDebt(Debt(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                customerName: name.text,
                customerPhone: phone.text,
                total: double.tryParse(total.text) ?? 0,
                paid: 0,
                date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              ));
              if (context.mounted) Navigator.pop(context);
              setState(() {});
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _pay(Debt d) async {
    final amt = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('سداد - ${d.customerName}', style: const TextStyle(color: AppColors.gold)),
        content: TextField(controller: amt, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'هيدفع كام؟ باقي ${_fmt.format(d.remaining)}')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('الغاء')),
          ElevatedButton(
            onPressed: () async {
              final v = double.tryParse(amt.text) ?? 0;
              final newPaid = d.paid + v;
              await DbService.updateDebt(Debt(
                id: d.id,
                customerName: d.customerName,
                customerPhone: d.customerPhone,
                total: d.total,
                paid: newPaid,
                date: d.date,
                status: newPaid >= d.total ? 'DONE' : 'OPEN',
              ));
              await DbService.addCash(v);
              if (context.mounted) Navigator.pop(context);
              setState(() {});
            },
            child: const Text('سدد'),
          ),
        ],
      ),
    );
  }

  Widget _trailing(Debt d) {
    if (d.status == 'DONE') {
      return const Icon(Icons.check_circle, color: Colors.green);
    }
    return TextButton(onPressed: () => _pay(d), child: const Text('سدد'));
  }

  @override
  Widget build(BuildContext context) {
    final list = DbService.getDebts();
    final openTotal = list.where((d) => d.status == 'OPEN').fold(0.0, (s, d) => s + d.remaining);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الأجل')),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.gold, onPressed: _addDebt, child: const Icon(Icons.add, color: AppColors.background)),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
            child: Text('ليك بره: ${_fmt.format(openTotal)}', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('مفيش آجل', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final d = list[i];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(d.customerName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text('باقي: ${_fmt.format(d.remaining)} من ${_fmt.format(d.total)}', style: const TextStyle(color: Colors.white54)),
                          trailing: _trailing(d),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
