import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'db_service.dart';

class NetworkService {
  Socket? _socket;
  bool get isConnected => _socket != null;

  Future<bool> login(String ip, String user, String pass) async {
    try {
      _socket = await Socket.connect(ip, 8728, timeout: const Duration(seconds: 5));
      final chal = await _loginStep(user, pass);
      if (chal == null) {
        await _close();
        return false;
      }
      if (chal.isEmpty) return true;
      final hash = _md5Response(pass, chal);
      final ok = await _loginStep(user, pass, response: hash);
      if (ok == null) {
        await _close();
        return false;
      }
      return true;
    } catch (_) {
      await _close();
      return false;
    }
  }

  Future<String?> _loginStep(String user, String pass, {String? response}) async {
    if (_socket == null) return null;
    final words = <String>['/login', '=name=$user'];
    if (response != null) {
      words.add('=response=$response');
    } else {
      words.add('=password=$pass');
    }
    _writeSentence(words);
    final res = await _readSentence();
    for (final w in res) {
      if (w == '!done') return '';
      if (w.startsWith('=ret=')) return w.substring(5);
    }
    return null;
  }

  String _md5Response(String pass, String chalHex) {
    final chal = <int>[];
    for (var i = 0; i < chalHex.length; i += 2) {
      chal.add(int.parse(chalHex.substring(i, i + 2), radix: 16));
    }
    final data = <int>[0, ...utf8.encode(pass), ...chal];
    return '00${md5.convert(data).toString()}';
  }

  void _writeSentence(List<String> words) {
    for (final w in words) {
      final b = utf8.encode(w);
      _socket!.add(_encodeLen(b.length));
      _socket!.add(b);
    }
    _socket!.add([0]);
  }

  List<int> _encodeLen(int len) {
    if (len < 0x80) return [len];
    if (len < 0x4000) return [0x80 | (len >> 8), len & 0xFF];
    return [0xC0 | (len >> 16), (len >> 8) & 0xFF, len & 0xFF];
  }

  Future<List<String>> _readSentence() async {
    final words = <String>[];
    final data = <int>[];
    await _socket!.first.then((chunk) {
      data.addAll(chunk);
    }).timeout(const Duration(seconds: 5), onTimeout: () => <int>[]);
    int pos = 0;
    while (pos < data.length) {
      final first = data[pos++];
      if (first == 0) break;
      int len = first;
      if ((first & 0x80) != 0) {
        if ((first & 0xC0) == 0x80) {
          len = ((first & 0x3F) << 8) + data[pos++];
        } else {
          len = ((first & 0x1F) << 16) + (data[pos++] << 8) + data[pos++];
        }
      }
      if (pos + len > data.length) break;
      words.add(utf8.decode(data.sublist(pos, pos + len)));
      pos += len;
    }
    return words;
  }

  Future<bool> createVoucherUser(String code) async {
    if (_socket == null) return false;
    try {
      _writeSentence(['/ip/hotspot/user/add', '=name=$code', '=password=$code', '=profile=default']);
      final res = await _readSentence();
      return res.contains('!done');
    } catch (_) {
      return false;
    }
  }

  Future<void> _close() async {
    try {
      await _socket?.close();
    } catch (_) {}
    _socket = null;
  }

  Future<void> disconnect() async => await _close();
  Future<void> saveLogin(String ip, String user, String pass, bool save) async => await DbService.saveMikrotik(ip, user, pass, save);
}
