import 'package:hive_flutter/hive_flutter.dart';

class DbService {
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBox);
    // هنضيف باقي الصناديق (المنتجات، الفواتير) في المراحل الجاية
  }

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
