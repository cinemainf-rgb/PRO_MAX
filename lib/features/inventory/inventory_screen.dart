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
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() => _products = DbService.getProducts());
  }

  void _showAddProductDialog({Product? existingProduct}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existingProduct?.name);
    final buyCtrl = TextEditingController(text: existingProduct?.buyPrice.toString());
    final sellCtrl = TextEditingController(text: existingProduct?.sellPrice.toString());
    final qtyCtrl = TextEditingController(text: existingProduct?.qty.toString());
    final barcodeCtrl = TextEditingController(text: existingProduct?.barcode);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(existingProduct == null ? 'إضافة منتج جديد' : 'تعديل المنتج', style: const TextStyle(color: AppColors.gold)),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم المنتج'), validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: barcodeCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الباركود/السيريال'))),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: AppColors.gold),
                      onPressed: () async {
                        Navigator.push(context, MaterialPageRoute(builder: (c) => const ScanScreen())).then((code) {
                          if (code != null) barcodeCtrl.text = code;
                        });
                      },
                    )
                  ],
                ),
                TextFormField(controller: buyCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'سعر الشراء')),
                TextFormField(controller: sellCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'سعر البيع'), validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                TextFormField(controller: qtyCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الكمية'), validator: (v) => v!.isEmpty ? 'مطلوب' : null),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final newProduct = Product(
                id: existingProduct?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text,
                buyPrice: double.tryParse(buyCtrl.text) ?? 0,
                sellPrice: double.parse(sellCtrl.text),
                qty: int.parse(qtyCtrl.text),
                barcode: barcodeCtrl.text,
              );
              await DbService.saveProduct(newProduct);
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
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.gold, onPressed: () => _showAddProductDialog(), child: const Icon(Icons.add, color: AppColors.background)),
      body: _products.isEmpty 
          ? const Center(child: Text('لا يوجد منتجات، اضغط + للإضافة', style: TextStyle(color: Colors.white54)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final p = _products[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      CircleAvatar(backgroundColor: p.qty <= 2 ? AppColors.error.withOpacity(0.2) : AppColors.primary, child: Text('${p.qty}', style: TextStyle(color: p.qty <= 2 ? AppColors.error : AppColors.goldLight, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('بيع: ${p.sellPrice} ج | شراء: ${p.buyPrice} ج', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            if(p.barcode.isNotEmpty) Text('باركود: ${p.barcode}', style: const TextStyle(color: AppColors.goldLight, fontSize: 11)),
                          ],
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blueAccent), onPressed: () => _showAddProductDialog(existingProduct: p)),
                      IconButton(icon: const Icon(Icons.delete, color: AppColors.error), onPressed: () async { await DbService.deleteProduct(p.id); _loadData(); }),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}
class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _isScanned = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مسح الباركود')),
      body: MobileScanner(
        controller: controller,
        onDetect: (capture) {
          if (_isScanned) return;
          final barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              _isScanned = true;
              Navigator.pop(context, barcode.rawValue);
              break;
            }
          }
        },
      ),
    );
  }
}
