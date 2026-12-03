import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../data/models/wallet.dart';
import '../../data/models/operation.dart';
import '../../data/models/product.dart';
import '../../data/models/net_card.dart';

class DbService {
  static const String walletsBox = 'wallets';
  static const String operationsBox = 'operations';
  static const String productsBox = 'products';
  static const String netCardsBox = 'net_cards';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(walletsBox);
    await Hive.openBox(operationsBox);
    await Hive.openBox(productsBox);
    await Hive.openBox(netCardsBox);
    await Hive.openBox(settingsBox);
  }

  // دالة مساعدة بتجيب الشهر الحالي (عشان الليمت)
  static String getCurrentMonthKey() {
    return DateFormat('MM-yyyy').format(DateTime.now());
  }

  // ===== الخزنة (الكاش) =====
  static double getCash() => (Hive.box(settingsBox).get('cash', defaultValue: 0.0) as num).toDouble();
  static Future<void> setCash(double amount) async => await Hive.box(settingsBox).put('cash', amount);

  // ===== المحافظ =====
  static List<Wallet> getWallets() => Hive.box(walletsBox).values.map((e) => Wallet.fromMap(e)).toList();
  static Future<void> saveWallet(Wallet wallet) async => await Hive.box(walletsBox).put(wallet.id, wallet.toMap());

  // ===== العمليات (سجل الحركات) =====
  static List<Operation> getOperations() => Hive.box(operationsBox).values.map((e) => Operation.fromMap(e)).toList();
  static Future<void> addOperation(Operation op) async => await Hive.box(operationsBox).put(op.id, op.toMap());

  // ===== المنتجات =====
  static List<Product> getProducts() => Hive.box(productsBox).values.map((e) => Product.fromMap(e)).toList();
  static Future<void> saveProduct(Product product) async => await Hive.box(productsBox).put(product.id, product.toMap());

  // ===== كروت الشبكة =====
  static List<NetCard> getNetCards() => Hive.box(netCardsBox).values.map((e) => NetCard.fromMap(e)).toList();
  static Future<void> saveNetCard(NetCard card) async => await Hive.box(netCardsBox).put(card.id, card.toMap());
}
