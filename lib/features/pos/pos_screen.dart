import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/printer_service.dart';
import '../../data/models/product.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});
  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final Map<String, int> _cart = {};
  String _pay = 'CASH';
  final _printer = PrinterService();

  double get _total {
    double t = 0;
    for (var e in _cart.entries) {
      final p = DbService.getProducts().firstWhere((x) => x.id == e.key);
      t += p.sellPrice * e.value;
    }
    return t;
  }

  void _scan() async {
    final code = await Navigator.push<String?>(context, MaterialPageRoute(builder: (_) => const _ScanPage()));
    if (code == null) return;
    final p = DbService.getProductByBarcode(code);
    if (p == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المنتج مش موجود')));
      return;
    }
    setState(() => _cart[p.id] = (_cart[p.id] ?? 0) + 1);
  }

  Future<void> _checkout() async {
    if (_cart.isEmpty) return;
    final products = DbService.getProducts();
    final items = <SaleItem>[];
    final maps = <Map<String, dynamic>>[];
    for (var e in _cart.entries) {
      final p = products.firstWhere((x) => x.id == e.key);
      items.add(SaleItem(productId: p.id, name: p.name, price: p.sellPrice, qty: e.value));
      maps.add({'name': p.name, 'qty': e.value, 'price': p.sellPrice});
      p.qty -= e.value;
      await DbService.updateProduct(p);
    }
    final now = DateTime.now();
    final date = DateFormat('yyyy-MM-dd').format(now);
    final time = DateFormat('HH:mm').format(now);
    final sale = Sale(id: now.millisecondsSinceEpoch.toString(), items: items, total: _total, date: date, time: time, payMethod: _pay);
    await DbService.addSale(sale);
    if (_pay == 'CASH') await DbService.addCash(_total);
    try { await _printer.printReceipt(items: maps, total: _total, date: '$date $time'); } catch (_) {}
    setState(() => _cart.clear());
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم البيع والطباعة')));
  }

  @override
  Widget build(BuildContext context) {
    final products = DbService.getProducts();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الكاشير'), actions: [IconButton(icon: const Icon(Icons.qr_code_scanner), onPressed: _scan)]),
      body: Column(children: [
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('اضف منتجات من المخزون', style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (_, i) {
                    final p = products[i];
                    return ListTile(
                      title: Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text('${p.sellPrice.toStringAsFixed(0)} ج - متاح ${p.qty}', style: const TextStyle(color: Colors.white54)),
                      trailing: IconButton(icon: const Icon(Icons.add_circle, color: AppColors.gold), onPressed: () => setState(() => _cart[p.id] = (_cart[p.id] ?? 0) + 1)),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.card,
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('الاجمالي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('${_total.toStringAsFixed(0)} ج', style: const TextStyle(color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: ChoiceChip(label: const Text('كاش'), selected: _pay == 'CASH', onSelected: (_) => setState(() => _pay = 'CASH'))),
              const SizedBox(width: 8),
              Expanded(child: ChoiceChip(label: const Text('محفظة'), selected: _pay == 'WALLET', onSelected: (_) => setState(() => _pay = 'WALLET'))),
            ]),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _checkout, child: const Text('بيع واطبع'))),
          ]),
        ),
      ]),
    );
  }
}

class _ScanPage extends StatelessWidget {
  const _ScanPage();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('صور الباركود')),
      body: MobileScanner(onDetect: (cap) {
        final v = cap.barcodes.firstOrNull?.rawValue;
        if (v != null) Navigator.pop(context, v);
      }),
    );
  }
}
