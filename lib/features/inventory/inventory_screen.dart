import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../data/models/product.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  Future<void> _add() async {
    final name = TextEditingController();
    final barcode = TextEditingController();
    final buy = TextEditingController();
    final sell = TextEditingController();
    final qty = TextEditingController();
    await showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: AppColors.card, title: const Text('منتج جديد', style: TextStyle(color: AppColors.gold)), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')), TextField(controller: barcode, decoration: const InputDecoration(labelText: 'الباركود')), TextField(controller: buy, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الشراء')), TextField(controller: sell, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر البيع')), TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية'))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('الغاء')), ElevatedButton(onPressed: () async { await DbService.addProduct(Product(id: DateTime.now().millisecondsSinceEpoch.toString(), name: name.text, barcode: barcode.text, buyPrice: double.tryParse(buy.text) ?? 0, sellPrice: double.tryParse(sell.text) ?? 0, qty: int.tryParse(qty.text) ?? 0, category: 'عام')); if (context.mounted) Navigator.pop(context); setState(() {}); }, child: const Text('حفظ'))]));
  }

  void _scanToAdd() async {
    await showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: AppColors.card, builder: (_) => SizedBox(height: MediaQuery.of(context).size.height * 0.7, child: MobileScanner(onDetect: (cap) {
      final code = cap.barcodes.firstOrNull?.rawValue;
      if (code == null) return;
      Navigator.pop(context);
      final p = DbService.getProductByBarcode(code);
      if (p == null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('مش موجود - اضفه: $code')));
      else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('موجود: ${p.name}')));
    })));
  }

  @override
  Widget build(BuildContext context) {
    final list = DbService.getProducts();
    return Scaffold(backgroundColor: AppColors.background, appBar: AppBar(title: const Text('المخزون'), actions: [IconButton(icon: const Icon(Icons.qr_code_scanner), onPressed: _scanToAdd)]), floatingActionButton: FloatingActionButton(backgroundColor: AppColors.gold, onPressed: _add, child: const Icon(Icons.add, color: AppColors.background)), body: ListView.builder(itemCount: list.length, itemBuilder: (_, i) { final p = list[i]; return ListTile(title: Text(p.name, style: const TextStyle(color: Colors.white)), subtitle: Text('باركود: ${p.barcode} - كمية: ${p.qty}', style: const TextStyle(color: Colors.white54)), trailing: Text('${p.sellPrice} ج', style: const TextStyle(color: AppColors.goldLight))); }));
  }
}
