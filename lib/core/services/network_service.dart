import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'db_service.dart';

class NetworkService {
  Socket? _socket;
  bool get isConnected => _socket != null;

  List<int> _encodeLen(int len) {
    if (len < 0x80) return [len];
    if (len < 0x4000) return [0x80 | (len >> 8), len & 0xFF];
    if (len < 0x200000) return [0xC0 | (len >> 16), (len >> 8) & 0xFF, len & 0xFF];
    return [0xE0 | (len >> 24), (len >> 16) & 0xFF, (len >> 8) & 0xFF, len & 0xFF];
  }

  Future<void> _sendWord(String word) async {
    final bytes = word.codeUnits;
    _socket!.add(_encodeLen(bytes.length));
    _socket!.add(bytes);
  }

  Future<void> _sendSentence(List<String> words) async {
    for (final w in words) await _sendWord(w);
    _socket!.add([0]);
    await _socket!.flush();
  }

  Future<List<String>> _readSentence() async {
    final words = <String>[];
    while (true) {
      final first = await _readByte();
      if (first == 0) break;
      int len = first;
      if ((first & 0x80) != 0) {
        if ((first & 0xC0) == 0x80) { len = ((first & 0x3F) << 8) + await _readByte(); }
        else if ((first & 0xE0) == 0xC0) { len = ((first & 0x1F) << 16) + (await _readByte() << 8) + await _readByte(); }
        else { len = ((first & 0x0F) << 24) + (await _readByte() << 16) + (await _readByte() << 8) + await _readByte(); }
      }
      final buf = <int>[];
      int left = len;
      await for (final chunk in _socket!) {
        buf.addAll(chunk);
        left -= chunk.length;
        if (left <= 0) break;
      }
      words.add(String.fromCharCodes(buf));
    }
    return words;
  }

  Future<int> _readByte() async {
    await for (final chunk in _socket!) {
      if (chunk.isNotEmpty) return chunk[0];
    }
    return 0;
  }

  Future<bool> login(String ip, String user, String pass) async {
    try {
      _socket = await Socket.connect(ip, 8728, timeout: const Duration(seconds: 5));
      await _sendSentence(['/login', '=name=$user', '=password=$pass']);
      final res = await _readSentence();
      String? challenge;
      for (final w in res) {
        if (w.startsWith('=ret=')) challenge = w.substring(5);
      }
      if (challenge != null) {
        final chalBytes = <int>[];
        for (var i = 0; i < challenge.length; i += 2) chalBytes.add(int.parse(challenge.substring(i, i + 2), radix: 16));
        final toHash = [0, ...pass.codeUnits, ...chalBytes];
        final md5Hash = md5.convert(toHash).toString();
        await _sendSentence(['/login', '=name=$user', '=response=00$md5Hash']);
        final res2 = await _readSentence();
        if (res2.any((w) => w == '!done')) return true;
        await _socket?.close();
        _socket = null;
        return false;
      }
      if (res.any((w) => w == '!done')) return true;
      await _socket?.close();
      _socket = null;
      return false;
    } catch (_) {
      try { await _socket?.close(); } catch (_) {}
      _socket = null;
      return false;
    }
  }

  Future<bool> createVoucherUser(String code) async {
    if (_socket == null) return false;
    try {
      await _sendSentence(['/ip/hotspot/user/add', '=name=$code', '=password=$code', '=profile=default']);
      final res = await _readSentence();
      return res.any((w) => w == '!done');
    } catch (_) { return false; }
  }

  Future<void> disconnect() async { try { await _socket?.close(); } catch (_) {} _socket = null; }
  Future<void> saveLogin(String ip, String user, String pass, bool save) async => await DbService.saveMikrotik(ip, user, pass, save);
}
