import 'package:router_os_client/router_os_client.dart';

class MikrotikService {
  RouterOSClient? _client;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  // الاتصال الحقيقي (بيستنى الرد الفعلي من الراوتر)
  Future<bool> connect(String host, String username, String password) async {
    try {
      _client = RouterOSClient(
        address: host, // الـ IP
        user: username,
        password: password,
        useSsl: false, // v5.18 غالباً مش بيستخدم SSL
        port: 8728,
      );

      // دالة login بترجع true لو الباسورد صح و false لو غلط
      bool loggedIn = await _client!.login();
      _isConnected = loggedIn;
      return loggedIn;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  // إنشاء مستخدم في الهوت سبوت
  Future<bool> createHotspotUser(String username, String password, String limitUptime) async {
    if (!_isConnected || _client == null) return false;
    try {
      // بنبعت الأمر للراوتر وبنجيب الرد الفعلي
      await _client!.talk([
        '/ip/hotspot/user/add',
        '=name=$username',
        '=password=$password',
        '=limit-uptime=$limitUptime',
        '=server=all'
      ]);
      return true;
    } catch (e) {
      return false;
    }
  }

  // قراءة المتصلين حالياً (عشان تضيف قسم المشتركين)
  Future<List<Map<String, String>>> getActiveUsers() async {
    if (!_isConnected || _client == null) return [];
    try {
      // بنطلب قائمة المتصلين وبنستقبل الرد كقائمة (List)
      List<Map<String, String>> users = await _client!.talk(['/ip/hotspot/active/print']);
      return users;
    } catch (e) {
      return [];
    }
  }

  // قفل الاتصال
  void disconnect() {
    _client?.close();
    _client = null;
    _isConnected = false;
  }
}
