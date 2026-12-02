import 'package:hive_flutter/hive_flutter.dart';

class BackupService {
  static Map<String, dynamic> exportAll() {
    final out = <String, dynamic>{};
    for (var name in ['products', 'wallets', 'sales', 'settings']) {
      final box = Hive.box(name);
      out[name] = {for (var k in box.keys) k.toString(): box.get(k)};
    }
    return out;
  }

  static Future<void> importAll(Map<String, dynamic> data) async {
    for (var e in data.entries) {
      final box = Hive.box(e.key);
      final map = Map<String, dynamic>.from(e.value as Map);
      for (var kv in map.entries) { await box.put(kv.key, kv.value); }
    }
  }
}
