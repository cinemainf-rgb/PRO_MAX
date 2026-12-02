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
  void _reload() => setState(() {});

  Future<void> _add({String barcode = ''}) async {
    final nameC = TextEditingController();
    final buyC = TextEditingController();
    final sellC = TextEditingController();
    final qtyC = TextEditingController(text: '1');
    final barC = TextEditingController(text: barcode);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('منتج جديد', style: TextStyle(color: AppColors.gold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameC, decoration: const InputDecoration(labelText: 'الاسم')),
          TextField(controller: buyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الشراء')),
          TextField(controller: sellC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر البيع')),
          TextField(controller: qtyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية')),
          TextField(controller: barC, decoration: const InputDecoration(labelText: 'الباركود')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('الغاء')),
          ElevatedButton(
            onPressed: () async {
              if (nameC.text.isEmpty) return;
              await DbService.addProduct(Product(id: DateTime.now().millisecondsSinceEpoch.toString(), name: nameC.text, buyPrice: double.tryParse(buyC.text) ?? 0, sellPrice: double.tryParse(sellC.text) ?? 0, qty: int.tryParse(qtyC.text) ?? 1, barcode: barC.text));
              if (context.mounted) Navigator.pop(context);
              _reload();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _scanAndAdd() async {
    final code = await Navigator.push<String?>(context, MaterialPageRoute(builder: (_) => const _ScanPage2()));
    if (code == null) return;
    final ex = DbService.getProductByBarcode(code);
    if (ex != null) {
      ex.qty += 1;
      await DbService.updateProduct(ex);
      _reload();
      return;
    }
    await _add(barcode: code);
  }

  @override
  Widget build(BuildContext context) {
    final list = DbService.getProducts();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المخزون'), actions: [IconButton(icon: const Icon(Icons.qr_code_scanner), onPressed: _scanAndAdd)]),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.gold, onPressed: () => _add(), child: const Icon(Icons.add, color: AppColors.background)),
      body: list.isEmpty
          ? const Center(child: Text('لا يوجد منتجات - صور باركود للاضافة', style: TextStyle(color: Colors.white54)))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final p = list[i];
                return ListTile(
                  title: Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('بيع ${p.sellPrice.toStringAsFixed(0)} - متاح ${p.qty} - ${p.barcode}', style: const TextStyle(color: Colors.white54)),
                  trailing: IconButton(icon: const Icon(Icons.delete, color: AppColors.error), onPressed: () async { await DbService.deleteProduct(p.id); _reload(); }),
                );
              },
            ),
    );
  }
}

class _ScanPage2 extends StatelessWidget {
  const _ScanPage2();
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('صور الباركود')), body: MobileScanner(onDetect: (cap) {
      final v = cap.barcodes.firstOrNull?.rawValue;
      if (v != null) Navigator.pop(context, v);
    }));
  }
}
