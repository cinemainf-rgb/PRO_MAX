import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/product.dart';
import '../../data/models/wallet.dart';
import '../../data/models/sale.dart';

class DbService {
  static const String productsBox = 'products';
  static const String walletsBox = 'wallets';
  static const String salesBox = 'sales';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(productsBox);
    await Hive.openBox(walletsBox);
    await Hive.openBox(salesBox);
    await Hive.openBox(settingsBox);
  }

  static List<Product> getProducts() {
    final box = Hive.box(productsBox);
    return box.values.map((e) => Product.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
  }

  static Future<void> addProduct(Product p) async => await Hive.box(productsBox).put(p.id, p.toMap());
  static Future<void> updateProduct(Product p) async => await addProduct(p);
  static Future<void> deleteProduct(String id) async => await Hive.box(productsBox).delete(id);
  static Product? getProductByBarcode(String barcode) {
    try { return getProducts().firstWhere((p) => p.barcode == barcode); } catch (_) { return null; }
  }

  static List<Wallet> getWallets() {
    final box = Hive.box(walletsBox);
    return box.values.map((e) => Wallet.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
  }
  static Future<void> addWallet(Wallet w) async => await Hive.box(walletsBox).put(w.id, w.toMap());
  static Future<void> deleteWallet(String id) async => await Hive.box(walletsBox).delete(id);
  static double get walletsBalance => getWallets().fold(0.0, (s, w) => s + w.balance);

  static Future<void> addSale(Sale s) async => await Hive.box(salesBox).put(s.id, s.toMap());
  static List<Sale> getSales() {
    final box = Hive.box(salesBox);
    return box.values.map((e) => Sale.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
  }

  static double getCash() => (Hive.box(settingsBox).get('cash', defaultValue: 0.0) as num).toDouble();
  static Future<void> setCash(double v) async => await Hive.box(settingsBox).put('cash', v);
  static Future<void> addCash(double v) async => await setCash(getCash() + v);

  static double get inventoryValue => getProducts().fold(0.0, (s, p) => s + (p.buyPrice * p.qty));
  static double get totalAssets => getCash() + walletsBalance + inventoryValue;

  static String get mikrotikIp => Hive.box(settingsBox).get('mikrotik_ip', defaultValue: '10.10.10.1') as String;
  static String get mikrotikUser => Hive.box(settingsBox).get('mikrotik_user', defaultValue: 'admin') as String;
  static String get mikrotikPass => Hive.box(settingsBox).get('mikrotik_pass', defaultValue: '') as String;
  static Future<void> saveMikrotik(String ip, String user, String pass) async {
    final box = Hive.box(settingsBox);
    await box.put('mikrotik_ip', ip);
    await box.put('mikrotik_user', user);
    await box.put('mikrotik_pass', pass);
  }
}
