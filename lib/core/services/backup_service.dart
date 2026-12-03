import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'db_service.dart';

class BackupService {
  static Future<String> backupToDrive(BuildContext context) async {
    try {
      final data = <String, dynamic>{};
      for (var name in [DbService.productsBox, DbService.walletsBox, DbService.salesBox, DbService.settingsBox, DbService.walletTxBox, DbService.vouchersBox, DbService.expensesBox]) {
        final box = Hive.box(name);
        data[name] = box.toMap().map((k, v) => MapEntry(k.toString(), v));
      }
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/fazlaka_pay_backup.json');
      await file.writeAsString(jsonEncode(data));
      return 'تم حفظ نسخة محلية';
    } catch (e) {
      return 'فشل الحفظ: $e';
    }
  }

  static Future<String> restoreFromDrive(BuildContext context) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/fazlaka_pay_backup.json');
      if (!await file.exists()) return 'مفيش نسخة محلية';
      final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      for (var entry in data.entries) {
        final box = Hive.box(entry.key);
        await box.clear();
        final map = entry.value as Map<String, dynamic>;
        for (var kv in map.entries) { await box.put(kv.key, kv.value); }
      }
      return 'تم الاسترجاع';
    } catch (e) {
      return 'فشل الاسترجاع: $e';
    }
  }
}
