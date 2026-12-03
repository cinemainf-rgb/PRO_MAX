import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'db_service.dart';

class BackupService {
  static const _fileName = 'fazlaka_pay_backup.json';

  static Future<String> backupToDrive(BuildContext context) async {
    try {
      final googleSignIn = GoogleSignIn(scopes: [drive.DriveApi.driveFileScope]);
      final account = await googleSignIn.signIn();
      if (account == null) return 'تم الالغاء';
      final auth = await account.authentication;
      final client = _AuthClient(auth.accessToken!);
      final api = drive.DriveApi(client);

      final data = <String, dynamic>{};
      for (var name in [DbService.productsBox, DbService.walletsBox, DbService.salesBox, DbService.settingsBox, DbService.walletTxBox, DbService.vouchersBox, DbService.expensesBox]) {
        final box = Hive.box(name);
        data[name] = box.toMap().map((k, v) => MapEntry(k.toString(), v));
      }
      final bytes = utf8.encode(jsonEncode(data));
      final tmp = await getTemporaryDirectory();
      final file = File('${tmp.path}/$_fileName');
      await file.writeAsBytes(bytes);

      final list = await api.files.list(q: "name='$_fileName' and trashed=false");
      final media = drive.Media(file.openRead(), bytes.length);
      if (list.files != null && list.files!.isNotEmpty) {
        await api.files.update(drive.File(name: _fileName), list.files!.first.id!, uploadOptions: drive.UploadOptions(media: media));
      } else {
        await api.files.create(drive.File(name: _fileName), uploadOptions: drive.UploadOptions(media: media));
      }
      return 'تم الحفظ على جوجل درايف';
    } catch (e) {
      return 'فشل الحفظ: $e';
    }
  }

  static Future<String> restoreFromDrive(BuildContext context) async {
    try {
      final googleSignIn = GoogleSignIn(scopes: [drive.DriveApi.driveFileScope]);
      final account = await googleSignIn.signIn();
      if (account == null) return 'تم الالغاء';
      final auth = await account.authentication;
      final client = _AuthClient(auth.accessToken!);
      final api = drive.DriveApi(client);
      final list = await api.files.list(q: "name='$_fileName' and trashed=false");
      if (list.files == null || list.files!.isEmpty) return 'مفيش نسخة على درايف';
      final media = await api.files.get(list.files!.first.id!, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
      final bytes = <int>[];
      await for (var chunk in media.stream) { bytes.addAll(chunk); }
      final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      for (var entry in data.entries) {
        final box = Hive.box(entry.key);
        await box.clear();
        final map = entry.value as Map<String, dynamic>;
        for (var kv in map.entries) { await box.put(kv.key, kv.value); }
      }
      return 'تم الاسترجاع - اقفل التطبيق وافتحه تاني';
    } catch (e) {
      return 'فشل الاسترجاع: $e';
    }
  }
}

class _AuthClient extends http.BaseClient {
  final String token;
  final _inner = http.Client();
  _AuthClient(this.token);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $token';
    return _inner.send(request);
  }
}
