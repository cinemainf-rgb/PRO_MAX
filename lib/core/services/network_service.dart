import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'db_service.dart';
import '../../data/models/voucher.dart';

class VoucherProfile {
  final int price;
  final String quota;
  final String profileName;
  final int limitBytes;
  final int durationDays;
  const VoucherProfile(this.price, this.quota, this.profileName, this.limitBytes, this.durationDays);
}

const List<VoucherProfile> voucherProfiles = [
  VoucherProfile(20, '2 GB', '20', 2147483648, 3),
  VoucherProfile(50, '8 GB', '50', 8589934592, 15),
  VoucherProfile(100, '20 GB', '100', 21474836480, 30),
  VoucherProfile(200, '45 GB', '200', 48318382080, 30),
];

String generateVoucherCode() {
  final r = Random();
  return List.generate(7, (_) => r.nextInt(10).toString()).join();
}

class NetworkService {
  Future<bool> testConnection(String ip, String user, String pass) async {
    try {
      final api = _MikrotikApi();
      final ok = await api.connectAndLogin(ip, user, pass);
      await api.close();
      return ok;
    } catch (_) { return false; }
  }

  Future<bool> createVoucherOnRouter({required String ip, required String user, required String pass, required String code, required VoucherProfile profile}) async {
    try {
      final api = _MikrotikApi();
      final ok = await api.connectAndLogin(ip, user, pass);
      if (!ok) { await api.close(); return false; }
      final done = await api.addHotspotUser(name: code, password: code, profile: profile.profileName, limitBytes: profile.limitBytes);
      await api.close();
      return done;
    } catch (_) { return false; }
  }

  Future<bool> stopVoucher({required String ip, required String user, required String pass, required String code}) async {
    try {
      final api = _MikrotikApi();
      final ok = await api.connectAndLogin(ip, user, pass);
      if (!ok) { await api.close(); return false; }
      final done = await api.disableHotspotUser(code);
      await api.close();
      return done;
    } catch (_) { return false; }
  }

  Future<bool> deleteVoucherFromRouter({required String ip, required String user, required String pass, required String code}) async {
    try {
      final api = _MikrotikApi();
      final ok = await api.connectAndLogin(ip, user, pass);
      if (!ok) { await api.close(); return false; }
      final done = await api.removeHotspotUser(code);
      await api.close();
      return done;
    } catch (_) { return false; }
  }

  Future<void> autoStopExpired({required String ip, required String user, required String pass}) async {
    for (var v in DbService.getVouchers()) {
      if (v.status == 'ACTIVE' && v.isExpired) {
        await stopVoucher(ip: ip, user: user, pass: pass, code: v.code);
        await DbService.updateVoucher(Voucher(code: v.code, price: v.price, quota: v.quota, profileName: v.profileName, createdDate: v.createdDate, durationDays: v.durationDays, status: 'STOPPED'));
      }
    }
  }
}

class _MikrotikApi {
  Socket? _socket;
  final List<int> _buf = [];

  Future<bool> connectAndLogin(String ip, String user, String pass) async {
    _socket = await Socket.connect(ip, 8728, timeout: const Duration(seconds: 5));
    await _writeSentence(['/login']);
    final res1 = await _readSentence();
    String challengeHex = '';
    for (var w in res1) { if (w.startsWith('=ret=')) challengeHex = w.substring(5); }
    if (challengeHex.isEmpty) return false;
    final challenge = _hexToBytes(challengeHex);
    final data = <int>[0, ...utf8.encode(pass), ...challenge];
    final digest = md5.convert(data).toString();
    await _writeSentence(['/login', '=name=$user', '=response=00$digest']);
    final res2 = await _readSentence();
    for (var w in res2) {
      if (w == '!done') return true;
      if (w == '!trap' || w == '!fatal') return false;
    }
    return false;
  }

  Future<bool> addHotspotUser({required String name, required String password, required String profile, required int limitBytes}) async {
    await _writeSentence(['/ip/hotspot/user/add', '=name=$name', '=password=$password', '=profile=$profile', '=limit-bytes-total=$limitBytes']);
    final res = await _readSentence();
    for (var w in res) { if (w == '!done') return true; if (w == '!trap' || w == '!fatal') return false; }
    return false;
  }

  Future<bool> disableHotspotUser(String name) async {
    final id = await _findUserId(name);
    if (id == null) return false;
    await _writeSentence(['/ip/hotspot/user/disable', '=.id=$id']);
    final res = await _readSentence();
    for (var w in res) { if (w == '!done') return true; }
    return false;
  }

  Future<bool> removeHotspotUser(String name) async {
    final id = await _findUserId(name);
    if (id == null) return false;
    await _writeSentence(['/ip/hotspot/user/remove', '=.id=$id']);
    final res = await _readSentence();
    for (var w in res) { if (w == '!done') return true; }
    return false;
  }

  Future<String?> _findUserId(String name) async {
    await _writeSentence(['/ip/hotspot/user/print', '?name=$name']);
    final res = await _readSentence();
    for (var w in res) { if (w.startsWith('=.id=')) return w.substring(5); }
    return null;
  }

  Future<void> close() async { try { await _socket?.close(); } catch (_) {} _socket = null; }

  Future<void> _writeSentence(List<String> words) async {
    final out = <int>[];
    for (var w in words) { final b = utf8.encode(w); out.addAll(_encodeLength(b.length)); out.addAll(b); }
    out.add(0);
    _socket!.add(out);
    await _socket!.flush();
  }

  Future<List<String>> _readSentence() async {
    final words = <String>[];
    while (true) {
      final len = await _readLength();
      if (len == 0) break;
      final bytes = await _readBytes(len);
      words.add(utf8.decode(bytes));
      if (words.length > 100) break;
    }
    return words;
  }

  Future<int> _readLength() async {
    final b0 = await _readByte();
    if (b0 < 0x80) return b0;
    if (b0 < 0xC0) { final b1 = await _readByte(); return ((b0 & 0x3F) << 8) | b1; }
    if (b0 < 0xE0) { final b1 = await _readByte(); final b2 = await _readByte(); return ((b0 & 0x1F) << 16) | (b1 << 8) | b2; }
    if (b0 < 0xF0) { final b1 = await _readByte(); final b2 = await _readByte(); final b3 = await _readByte(); return ((b0 & 0x0F) << 24) | (b1 << 16) | (b2 << 8) | b3; }
    final b1 = await _readByte(); final b2 = await _readByte(); final b3 = await _readByte(); final b4 = await _readByte();
    return (b1 << 24) | (b2 << 16) | (b3 << 8) | b4;
  }

  Future<int> _readByte() async {
    while (_buf.isEmpty) { final chunk = await _socket!.first; _buf.addAll(chunk); }
    return _buf.removeAt(0);
  }

  Future<List<int>> _readBytes(int n) async {
    while (_buf.length < n) { final chunk = await _socket!.first; _buf.addAll(chunk); }
    final out = _buf.sublist(0, n);
    _buf.removeRange(0, n);
    return out;
  }

  List<int> _encodeLength(int len) {
    if (len < 0x80) return [len];
    if (len < 0x4000) return [0x80 | (len >> 8), len & 0xFF];
    if (len < 0x200000) return [0xC0 | (len >> 16), (len >> 8) & 0xFF, len & 0xFF];
    if (len < 0x10000000) return [0xE0 | (len >> 24), (len >> 16) & 0xFF, (len >> 8) & 0xFF, len & 0xFF];
    return [0xF0, (len >> 24) & 0xFF, (len >> 16) & 0xFF, (len >> 8) & 0xFF, len & 0xFF];
  }

  List<int> _hexToBytes(String hex) {
    final out = <int>[];
    for (var i = 0; i < hex.length; i += 2) { out.add(int.parse(hex.substring(i, i + 2), radix: 16)); }
    return out;
  }
}
