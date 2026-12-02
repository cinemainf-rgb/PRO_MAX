import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../data/models/product.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() => _products = DbService.getProducts());
  }

  void _showAddProductDialog() {
    final nameCtrl = TextEditingController();
    final buyCtrl = TextEditingController();
    final sellCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final barcodeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('إضافة منتج جديد', style: TextStyle(color: AppColors.gold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم المنتج')),
              TextField(controller: buyCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'سعر الشراء')),
              TextField(controller: sellCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'سعر البيع')),
              TextField(controller: qtyCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الكمية')),
              TextField(controller: barcodeCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الباركود (اختياري)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty || sellCtrl.text.isEmpty) return;
              final newProduct = Product(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text,
                buyPrice: double.tryParse(buyCtrl.text) ?? 0,
                sellPrice: double.tryParse(sellCtrl.text) ?? 0,
                qty: int.tryParse(qtyCtrl.text) ?? 0,
                barcode: barcodeCtrl.text,
              );
              await DbService.addProduct(newProduct);
              _loadData();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('حفظ'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المخزون')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.gold,
        onPressed: _showAddProductDialog,
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: _products.isEmpty 
          ? const Center(child: Text('لا يوجد منتجات', style: TextStyle(color: Colors.white54)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final p = _products[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: p.qty <= 2 ? AppColors.error.withOpacity(0.2) : AppColors.gold.withOpacity(0.1),
                        child: Text('${p.qty}', style: TextStyle(color: p.qty <= 2 ? AppColors.error : AppColors.gold, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('بيع: ${p.sellPrice} ج | شراء: ${p.buyPrice} ج', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.error),
                        onPressed: () async {
                          await DbService.deleteProduct(p.id);
                          _loadData();
                        },
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}
