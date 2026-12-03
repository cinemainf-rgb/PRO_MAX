import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../data/models/product.dart';
import '../../data/models/wallet.dart';
import '../../data/models/sale.dart';
import '../../data/models/wallet_transaction.dart';
import '../../data/models/voucher.dart';
import '../../data/models/debt.dart';

class DbService {
  static const String productsBox = 'products';
  static const String walletsBox = 'wallets';
  static const String salesBox = 'sales';
  static const String settingsBox = 'settings';
  static const String walletTxBox = 'wallet_tx';
  static const String vouchersBox = 'vouchers';
  static const String expensesBox = 'expenses';
  static const String debtsBox = 'debts';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(productsBox);
    await Hive.openBox(walletsBox);
    await Hive.openBox(salesBox);
    await Hive.openBox(settingsBox);
    await Hive.openBox(walletTxBox);
    await Hive.openBox(vouchersBox);
    await Hive.openBox(expensesBox);
    await Hive.openBox(debtsBox);
    await _checkMonthlyClose();
  }

  static Future<void> _checkMonthlyClose() async {
    final box = Hive.box(settingsBox);
    final lastMonth = box.get('last_month', defaultValue: '') as String;
    final nowMonth = DateFormat('yyyy-MM').format(DateTime.now());
    if (lastMonth.isEmpty) {
      await box.put('last_month', nowMonth);
      return;
    }
    if (lastMonth != nowMonth) {
      await box.put('last_month', nowMonth);
    }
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
  static Future<void> updateWallet(Wallet w) async => await addWallet(w);
  static Future<void> deleteWallet(String id) async => await Hive.box(walletsBox).delete(id);
  static double get walletsBalance => getWallets().fold(0.0, (s, w) => s + w.balance);

  static Future<void> addWalletTransaction(WalletTransaction t) async => await Hive.box(walletTxBox).put(t.id, t.toMap());
  static List<WalletTransaction> getWalletTransactions() {
    final box = Hive.box(walletTxBox);
    return box.values.map((e) => WalletTransaction.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
  }

  static Future<void> addSale(Sale s) async => await Hive.box(salesBox).put(s.id, s.toMap());
  static List<Sale> getSales() {
    final box = Hive.box(salesBox);
    return box.values.map((e) => Sale.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
  }

  static Future<void> addVoucher(Voucher v) async => await Hive.box(vouchersBox).put(v.code, v.toMap());
  static Future<void> updateVoucher(Voucher v) async => await addVoucher(v);
  static Future<void> deleteVoucher(String code) async => await Hive.box(vouchersBox).delete(code);
  static List<Voucher> getVouchers() {
    final box = Hive.box(vouchersBox);
    return box.values.map((e) => Voucher.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
  }

  static Future<void> addDebt(Debt d) async => await Hive.box(debtsBox).put(d.id, d.toMap());
  static Future<void> updateDebt(Debt d) async => await addDebt(d);
  static Future<void> deleteDebt(String id) async => await Hive.box(debtsBox).delete(id);
  static List<Debt> getDebts() {
    final box = Hive.box(debtsBox);
    return box.values.map((e) => Debt.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList();
  }

  static Future<void> addExpense({required String section, required double amount, required String note}) async {
    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();
    await Hive.box(expensesBox).put(id, {
      'id': id,
      'section': section,
      'amount': amount,
      'note': note,
      'monthKey': DateFormat('yyyy-MM').format(now),
      'date': DateFormat('yyyy-MM-dd HH:mm').format(now),
    });
  }
  static List<Map<String, dynamic>> getExpenses({String? section}) {
    final box = Hive.box(expensesBox);
    final list = box.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    if (section == null) return list;
    return list.where((e) => e['section'] == section).toList();
  }
  static double expensesOf(String section, String monthKey) {
    return getExpenses(section: section).where((e) => e['monthKey'] == monthKey).fold(0.0, (s, e) => s + ((e['amount'] as num?)?.toDouble() ?? 0));
  }

  static double getCash() => (Hive.box(settingsBox).get('cash', defaultValue: 0.0) as num).toDouble();
  static Future<void> setCash(double v) async => await Hive.box(settingsBox).put('cash', v);
  static Future<void> addCash(double v) async => await setCash(getCash() + v);

  static double get inventoryValue => getProducts().fold(0.0, (s, p) => s + (p.buyPrice * p.qty));
  static double get totalAssets => getCash() + walletsBalance + inventoryValue;

  static String get mikrotikIp => Hive.box(settingsBox).get('mikrotik_ip', defaultValue: '') as String;
  static String get mikrotikUser => Hive.box(settingsBox).get('mikrotik_user', defaultValue: '') as String;
  static String get mikrotikPass => Hive.box(settingsBox).get('mikrotik_pass', defaultValue: '') as String;
  static bool get mikrotikSave => Hive.box(settingsBox).get('mikrotik_save', defaultValue: false) as bool;
  static Future<void> saveMikrotik(String ip, String user, String pass, bool save) async {
    final box = Hive.box(settingsBox);
    await box.put('mikrotik_save', save);
    if (save) {
      await box.put('mikrotik_ip', ip);
      await box.put('mikrotik_user', user);
      await box.put('mikrotik_pass', pass);
    } else {
      await box.delete('mikrotik_ip');
      await box.delete('mikrotik_user');
      await box.delete('mikrotik_pass');
    }
  }

  static String get currentMonthKey => DateFormat('yyyy-MM').format(DateTime.now());
}
