import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../data/models/product.dart';
import '../../data/models/operation.dart';
import '../../data/models/wallet.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});
  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  List<Product> _products = [];
  Map<String, int> _cart = {}; // ID المنتج : الكمية
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    setState(() => _products = DbService.getProducts());
  }

  // حساب إجمالي السلة
  double get _cartTotal {
    double total = 0;
    _cart.forEach((productId, qty) {
      final p = _products.firstWhere((e) => e.id == productId);
      total += p.sellPrice * qty;
    });
    return total;
  }

  void _addToCart(Product p) {
    if (p.qty <= (_cart[p.id] ?? 0)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الكمية غير متوفرة!'), backgroundColor: AppColors.error));
      return;
    }
    setState(() => _cart[p.id] = (_cart[p.id] ?? 0) + 1);
    HapticFeedback.lightImpact();
  }

  void _removeFromCart(String id) {
    setState(() {
      if ((_cart[id] ?? 0) > 1) {
        _cart[id] = _cart[id]! - 1;
      } else {
        _cart.remove(id);
      }
    });
    HapticFeedback.lightImpact();
  }

  void _openScanner() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const BarcodeScannerScreen())).then((scannedCode) {
      if (scannedCode != null && scannedCode is String) {
        try {
          final product = _products.firstWhere((p) => p.barcode == scannedCode);
          _addToCart(product);
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الباركود ده مش موجود في المخزون'), backgroundColor: AppColors.error));
        }
      }
    });
  }

  Future<void> _showCheckoutDialog() async {
    final wallets = DbService.getWallets();
    String selectedMethod = 'CASH';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.card,
            title: const Text('إتمام الدفع', style: TextStyle(color: AppColors.gold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('طريقة الدفع:', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedMethod,
                  dropdownColor: AppColors.card,
                  style: const TextStyle(color: Colors.white),
                  items: [
                    const DropdownMenuItem(value: 'CASH', child: Text('الخزنة (كاش)')),
                    ...wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))),
                  ],
                  onChanged: (val) => setDialogState(() => selectedMethod = val!),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
              ElevatedButton(
                onPressed: () async {
                  await _processSale(selectedMethod, wallets);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('تأكيد الدفع'),
              )
            ],
          );
        }
      ),
    );
  }

  Future<void> _processSale(String payMethod, List<Wallet> wallets) async {
    double total = _cartTotal;
    
    // 1. خصم الكميات من المخزون
    for (var entry in _cart.entries) {
      final p = _products.firstWhere((e) => e.id == entry.key);
      p.qty -= entry.value;
      await DbService.saveProduct(p);
    }

    // 2. إضافة الفلوس
    if (payMethod == 'CASH') {
      double currentCash = DbService.getCash();
      await DbService.setCash(currentCash + total);
    } else {
      var w = wallets.firstWhere((e) => e.id == payMethod);
      w.balance += total;
      await DbService.saveWallet(w);
    }

    // 3. تسجيل العملية
    final op = Operation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      section: 'STOCK',
      type: 'SALE',
      description: 'فاتورة مبيعات (${_cart.length} صنف)',
      amount: total,
      fee: total, // هنا الربح كامل (هنحسبه بالفرق لاحقاً لو حابب)
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      time: DateFormat('HH:mm').format(DateTime.now()),
      monthKey: DbService.getCurrentMonthKey(),
      referenceId: 'POS',
    );
    await DbService.addOperation(op);

    // 4. تفريغ السلة
    setState(() {
      _cart.clear();
      _loadProducts(); 
    });

    HapticFeedback.heavyImpact();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت عملية البيع بنجاح ✅'), backgroundColor: AppColors.success));
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _products.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()) || p.barcode.contains(_searchQuery)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الكاشير'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: AppColors.gold, size: 28),
            onPressed: _openScanner,
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'ابحث بالاسم أو الباركود...',
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
              ),
            ),
          ),
          Expanded(
            child: filteredProducts.isEmpty 
              ? const Center(child: Text('لا يوجد منتجات', style: TextStyle(color: AppColors.textSecondary)))
              : GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.9,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final p = filteredProducts[index];
                return InkWell(
                  onTap: () => _addToCart(p),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.qty <= 2 ? AppColors.error.withOpacity(0.5) : Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2, color: AppColors.goldLight, size: 32),
                        const SizedBox(height: 8),
                        Text(p.name, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text('${p.sellPrice} ج', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
                        Text('متاح: ${p.qty}', style: TextStyle(color: p.qty <= 2 ? AppColors.error : AppColors.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // شريط السلة السفلي
          if (_cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -5))],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: Text('${_cart.length}', style: const TextStyle(color: AppColors.goldLight, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('الإجمالي', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        Text(NumberFormat.currency(symbol: 'ج', decimalDigits: 0).format(_cartTotal), style: const TextStyle(color: AppColors.goldLight, fontSize: 20, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _showCheckoutDialog,
                    child: const Text('الدفع'),
                  )
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// شاشة الباركود
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});
  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مسح الباركود')),
      body: MobileScanner(
        controller: controller,
        onDetect: (BarcodeCapture capture) {
          if (_isScanned) return;
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              _isScanned = true;
              HapticFeedback.mediumImpact();
              Navigator.pop(context, barcode.rawValue);
              break;
            }
          }
        },
      ),
    );
  }
}
