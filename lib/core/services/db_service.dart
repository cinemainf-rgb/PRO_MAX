import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

// استدعاء الموديلز
import '../../data/models/wallet.dart';
import '../../data/models/operation.dart';
import '../../data/models/product.dart';
import '../../data/models/net_card.dart';

class DbService {
  // أسماء الصناديق (الجداول) في قاعدة البيانات
  static const String walletsBox = 'wallets_box';
  static const String operationsBox = 'operations_box';
  static const String productsBox = 'products_box';
  static const String netCardsBox = 'net_cards_box';
  static const String settingsBox = 'settings_box';

  // ===== دالة التشغيل والتهيئة =====
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // فتح كل الصناديق
    await Hive.openBox(walletsBox);
    await Hive.openBox(operationsBox);
    await Hive.openBox(productsBox);
    await Hive.openBox(netCardsBox);
    await Hive.openBox(settingsBox);
  }

  // دالة مساعدة بتجيب الشهر الحالي (مثلاً "12-2026") عشان الليمت الشهري
  static String getCurrentMonthKey() {
    return DateFormat('MM-yyyy').format(DateTime.now());
  }

  // ================= الخزنة (الكاش) =================
  static double getCash() {
    final box = Hive.box(settingsBox);
    return (box.get('cash', defaultValue: 0.0) as num).toDouble();
  }

  static Future<void> setCash(double amount) async {
    final box = Hive.box(settingsBox);
    await box.put('cash', amount);
  }

  // ================= المحافظ =================
  static List<Wallet> getWallets() {
    final box = Hive.box(walletsBox);
    return box.values.map((e) => Wallet.fromMap(e)).toList();
  }

  static Future<void> saveWallet(Wallet wallet) async {
    final box = Hive.box(walletsBox);
    await box.put(wallet.id, wallet.toMap());
  }

  static Future<void> deleteWallet(String id) async {
    final box = Hive.box(walletsBox);
    await box.delete(id);
  }

  // ================= العمليات (سجل الحركات) =================
  static List<Operation> getOperations() {
    final box = Hive.box(operationsBox);
    // بنجيبهم ونعكس ترتيبهم عشان الأحدث يظهر الأول
    return box.values.map((e) => Operation.fromMap(e)).toList().reversed.toList();
  }

  static Future<void> addOperation(Operation op) async {
    final box = Hive.box(operationsBox);
    await box.put(op.id, op.toMap());
  }

  // ================= المنتجات (المخزون) =================
  static List<Product> getProducts() {
    final box = Hive.box(productsBox);
    return box.values.map((e) => Product.fromMap(e)).toList();
  }

  static Future<void> saveProduct(Product product) async {
    final box = Hive.box(productsBox);
    await box.put(product.id, product.toMap());
  }

  static Future<void> deleteProduct(String id) async {
    final box = Hive.box(productsBox);
    await box.delete(id);
  }

  // ================= كروت الشبكة (المايكروتيك) =================
  static List<NetCard> getNetCards() {
    final box = Hive.box(netCardsBox);
    return box.values.map((e) => NetCard.fromMap(e)).toList().reversed.toList();
  }

  static Future<void> saveNetCard(NetCard card) async {
    final box = Hive.box(netCardsBox);
    await box.put(card.id, card.toMap());
  }

  static Future<void> deleteNetCard(String id) async {
    final box = Hive.box(netCardsBox);
    await box.delete(id);
  }
}
