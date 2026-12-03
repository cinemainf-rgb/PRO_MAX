import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/printer_service.dart';
import '../../data/models/product.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';
import '../inventory/inventory_screen.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});
  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final Map<String, int> _cart = {};
  final _printer = PrinterService();
  final _search = TextEditingController();

  double get _total {
    double t = 0;
    for (var e in _cart.entries) {
      final p = DbService.getProducts().firstWhere((x) => x.id == e.key);
      t += p.sellPrice * e.value;
    }
    return t;
  }

  void _add(Product p) => setState(() => _cart[p.id] = (_cart[p.id] ?? 0) + 1);

  void _scan() async {
    await showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: AppColors.card, builder: (_) => SizedBox(height: MediaQuery.of(context).size.height * 0.7, child: MobileScanner(onDetect: (cap) {
      final code = cap.barcodes.firstOrNull?.rawValue;
      if (code == null) return;
      Navigator.pop(context);
      final p = DbService.getProductByBarcode(code);
      if (p == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('مش موجود: $code')));
        return;
      }
      _add(p);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اضافة ${p.name}')));
    })));
  }

  Future<void> _checkout() async {
    if (_cart.isEmpty) return;
    final now = DateTime.now();
    final items = <SaleItem>[];
    for (var e in _cart.entries) {
      final p = DbService.getProducts().firstWhere((x) => x.id == e.key);
      p.qty -= e.value;
      await DbService.updateProduct(p);
      items.add(SaleItem(productId: p.id, name: p.name, price: p.sellPrice, qty: e.value));
    }
    final sale = Sale(id: now.millisecondsSinceEpoch.toString(), items: items, total: _total, date: DateFormat('yyyy-MM-dd').format(now), time: DateFormat('HH:mm').format(now), payMethod: 'CASH');
    await DbService.addSale(sale);
    await DbService.addCash(_total);
    try { await _printer.printReceipt(items: items, total: _total); } catch (_) {}
    setState(() => _cart.clear());
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم البيع والطباعة')));
  }

  @override
  Widget build(BuildContext context) {
    final products = DbService.getProducts();
    final filtered = _search.text.isEmpty ? products : products.where((p) => p.name.contains(_search.text) || p.barcode.contains(_search.text)).toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الكاشير'), actions: [IconButton(icon: const Icon(Icons.inventory), onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen())); setState(() {}); })]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: TextField(controller: _search, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'بحث بالاسم او الباركود', prefixIcon: Icon(Icons.search)))), const SizedBox(width: 8), IconButton(style: IconButton.styleFrom(backgroundColor: AppColors.gold), onPressed: _scan, icon: const Icon(Icons.qr_code_scanner, color: AppColors.background))])),
        Expanded(child: GridView.builder(padding: const EdgeInsets.all(12), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.3), itemCount: filtered.length, itemBuilder: (_, i) { final p = filtered[i]; return GestureDetector(onTap: () => _add(p), child: Container(decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)), padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), const Spacer(), Text('${p.sellPrice} ج', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold)), Text('متاح: ${p.qty}', style: const TextStyle(color: Colors.white54, fontSize: 12))]))); })),
        if (_cart.isNotEmpty) Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.vertical(top: Radius.circular(20))), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('الاجمالي: $_total ج', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), TextButton(onPressed: () => setState(() => _cart.clear()), child: const Text('مسح'))]), const SizedBox(height: 8), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _checkout, child: const Text('بيع وطباعة')))])),
      ]),
    );
  }
}
