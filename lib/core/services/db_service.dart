import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/product.dart';
import '../../data/models/wallet.dart';
import '../../data/models/sale.dart';
import '../../data/models/expense.dart';
import '../../data/models/debt.dart';

class DbService {
  static const String productsBox = 'products';
  static const String walletsBox = 'wallets';
  static const String salesBox = 'sales';
  static const String expensesBox = 'expenses';
  static const String debtsBox = 'debts';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // فتح الصناديق (الجداول)
    await Hive.openBox(productsBox);
    await Hive.openBox(walletsBox);
    await Hive.openBox(salesBox);
    await Hive.openBox(expensesBox);
    await Hive.openBox(debtsBox);
    await Hive.openBox(settingsBox);
  }

  // ===== المنتجات =====
  static List<Product> getProducts() {
    final box = Hive.box(productsBox);
    return box.values.map((e) => Product.fromMap(e)).toList();
  }
  
  static Future<void> addProduct(Product product) async {
    final box = Hive.box(productsBox);
    await box.put(product.id, product.toMap());
  }

  // ===== المحافظ =====
  static List<Wallet> getWallets() {
    final box = Hive.box(walletsBox);
    return box.values.map((e) => Wallet.fromMap(e)).toList();
  }
  
  static double get walletsBalance => getWallets().fold(0.0, (s, w) => s + w.balance);

  // ===== الخزنة (الكاش) =====
  static double getCash() {
    final box = Hive.box(settingsBox);
    return (box.get('cash', defaultValue: 0.0) as num).toDouble();
  }

  static Future<void> setCash(double amount) async {
    final box = Hive.box(settingsBox);
    await box.put('cash', amount);
  }

  // ===== الإعدادات =====
  static bool isLocked() {
    final box = Hive.box(settingsBox);
    return box.get('is_locked', defaultValue: true);
  }

  static Future<void> setLocked(bool isLocked) async {
    final box = Hive.box(settingsBox);
    await box.put('is_locked', isLocked);
  }
}
// ===== المبيعات =====
static Future<void> addSale(Sale sale) async {
  final box = Hive.box(salesBox);
  await box.put(sale.id, sale.toMap());
}

static List<Sale> getSales() {
  final box = Hive.box(salesBox);
  return box.values.map((e) => Sale.fromMap(e)).toList();
}

// ===== إضافة محفظة جديدة =====
static Future<void> addWallet(Wallet wallet) async {
  final box = Hive.box(walletsBox);
  await box.put(wallet.id, wallet.toMap());
}
