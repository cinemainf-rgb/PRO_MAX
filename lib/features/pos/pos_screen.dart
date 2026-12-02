import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/printer_service.dart'; // خدمة الطباعة
import '../../data/models/product.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});
  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  List<Product> _products = [];
  List<SaleItem> _cart = [];
  String _searchQuery = "";
  
  // خدمة الطباعة
  final PrinterService _printerService = PrinterService();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    setState(() {
      _products = DbService.getProducts();
    });
  }

  double get _cartTotal => _cart.fold(0.0, (sum, item) => sum + (item.price * item.qty));

  void _addToCart(Product product) {
    if (product.qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الكمية غير متوفرة في المخزون!'), backgroundColor: AppColors.error));
      return;
    }

    setState(() {
      int index = _cart.indexWhere((item) => item.productId == product.id);
      if (index >= 0) {
        if (_cart[index].qty < product.qty) {
          _cart[index].qty++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('وصلت للحد الأقصى من المخزون!'), backgroundColor: AppColors.warning));
        }
      } else {
        _cart.add(SaleItem(productId: product.id, name: product.name, price: product.sellPrice, qty: 1));
      }
    });
    HapticFeedback.lightImpact();
  }

  void _removeFromCart(SaleItem item) {
    setState(() {
      if (item.qty > 1) {
        item.qty--;
      } else {
        _cart.remove(item);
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

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _products.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()) || p.barcode.contains(_searchQuery)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الكاشير (نقطة البيع)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: AppColors.gold, size: 28),
            onPressed: _openScanner,
          )
        ],
      ),
      body: Row(
        children: [
          // الجزء الشمال: المنتجات
          Expanded(
            flex: 6,
            child: Column(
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
              ],
            ),
          ),
          
          // الجزء اليمين: السلة
          Expanded(
            flex: 4,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('سلة المشتريات', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: _cart.isEmpty
                        ? const Center(child: Text('السلة فاضية', style: TextStyle(color: AppColors.textSecondary)))
                        : ListView.builder(
                            itemCount: _cart.length,
                            itemBuilder: (context, index) {
                              final item = _cart[index];
                              return ListTile(
                                title: Text(item.name, style: const TextStyle(color: Colors.white, fontSize: 14)),
                                subtitle: Text('${item.price} ج', style: const TextStyle(color: AppColors.textSecondary)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: const Icon(Icons.remove_circle, color: AppColors.error), onPressed: () => _removeFromCart(item)),
                                    Text('${item.qty}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                    IconButton(icon: const Icon(Icons.add_circle, color: AppColors.success), onPressed: () {
                                      final p = _products.firstWhere((e) => e.id == item.productId);
                                      _addToCart(p);
                                    }),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('الإجمالي:', style: TextStyle(color: Colors.white, fontSize: 18)),
                            Text(NumberFormat.currency(symbol: 'ج', decimalDigits: 0).format(_cartTotal), style: const TextStyle(color: AppColors.goldLight, fontSize: 24, fontWeight: FontWeight.w900)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _cart.isEmpty ? null : () => _showCheckoutDialog(context),
                            child: const Text('الدفع الآن'),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context) {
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
                  await _processSale(selectedMethod);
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

  Future<void> _processSale(String payMethod) async {
    // 1. خصم الكميات من المخزون
    for (var item in _cart) {
      var p = _products.firstWhere((e) => e.id == item.productId);
      p.qty -= item.qty;
      await DbService.addProduct(p); // تحديث المنتج في قاعدة البيانات
    }

    // 2. إضافة الفلوس للخزنة أو المحفظة
    if (payMethod == 'CASH') {
      double currentCash = DbService.getCash();
      await DbService.setCash(currentCash + _cartTotal);
    } else {
      var wallets = DbService.getWallets();
      var w = wallets.firstWhere((e) => e.id == payMethod);
      w.balance += _cartTotal;
      await DbService.addWallet(w);
    }

    // 3. تسجيل الفاتورة في قاعدة البيانات
    final sale = Sale(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: List.from(_cart),
      total: _cartTotal,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      time: DateFormat('HH:mm').format(DateTime.now()),
      payMethod: payMethod,
    );
    await DbService.addSale(sale);

    // 4. محاولة طباعة الفاتورة
    try {
      bool? isConnected = await _printerService.bluetooth.isConnected;
      if (isConnected == true) {
        await _printerService.printReceipt(
          storeName: 'FAZLAKA MASTER',
          items: sale.items.map((e) => {'name': e.name, 'qty': e.qty, 'price': e.price}).toList(),
          total: sale.total,
          date: '${sale.date} ${sale.time}',
        );
      }
    } catch (e) {
      debugPrint('Printer Error: $e');
    }

    // 5. تفريغ السلة وتحديث الشاشة
    setState(() {
      _cart.clear();
      _loadProducts(); 
    });

    HapticFeedback.heavyImpact();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت عملية البيع بنجاح ✅'), backgroundColor: AppColors.success));
    }
  }
}

// شاشة قراءة الباركود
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
