import 'package:router_os_client/router_os_client.dart';

class MikrotikService {
  RouterOSClient? _client;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  // الاتصال الحقيقي
  Future<bool> connect(String host, String username, String password) async {
    try {
      _client = RouterOSClient(
        address: host,
        user: username,
        password: password,
        port: 8728,
        useSsl: false,
      );
      bool loggedIn = await _client!.login();
      _isConnected = loggedIn;
      return loggedIn;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  // جلب المتصلين حالياً (المشتركين)
  Future<List<Map<String, dynamic>>> getActiveUsers() async {
    if (!_isConnected || _client == null) return [];
    try {
      // قراءة قائمة المتصلين
      List<Map<String, dynamic>> users = await _client!.talk(['/ip/hotspot/active/print']);
      return users;
    } catch (e) {
      return [];
    }
  }

  // جلب كل الكروت اللي على الراوتر
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    if (!_isConnected || _client == null) return [];
    try {
      List<Map<String, dynamic>> users = await _client!.talk(['/ip/hotspot/user/print']);
      return users;
    } catch (e) {
      return [];
    }
  }

  // إنشاء كارت حقيقي
  Future<bool> createHotspotUser(String username, String password, String limitUptime) async {
    if (!_isConnected || _client == null) return false;
    try {
      await _client!.talk([
        '/ip/hotspot/user/add',
        '=name=$username',
        '=password=$password',
        '=limit-uptime=$limitUptime',
      ]);
      return true;
    } catch (e) {
      return false;
    }
  }

  // طرد مستخدم (فصل النت عنه)
  Future<bool> disconnectUser(String id) async {
    if (!_isConnected || _client == null) return false;
    try {
      await _client!.talk(['/ip/hotspot/active/remove', '=.id=$id']);
      return true;
    } catch (e) {
      return false;
    }
  }

  // حذف كارت من الراوتر
  Future<bool> deleteUser(String id) async {
    if (!_isConnected || _client == null) return false;
    try {
      await _client!.talk(['/ip/hotspot/user/remove', '=.id=$id']);
      return true;
    } catch (e) {
      return false;
    }
  }

  void disconnect() {
    _client?.close();
    _client = null;
    _isConnected = false;
  }
}
