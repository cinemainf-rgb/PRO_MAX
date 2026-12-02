class NetworkService {
  bool _isConnected = false;

  Future<bool> connect(String ip, String user, String pass) async {
    // هنا بنحاكي الاتصال بالراوتر (بياخد ثانية ويرجع نجاح)
    await Future.delayed(const Duration(seconds: 1));
    _isConnected = true;
    return _isConnected;
  }

  Future<List<Map<String, dynamic>>> getActiveUsers() async {
    if (!_isConnected) return [];
    // داتا تجريبية للمتصلين
    return [
      {'id': '1', 'name': 'FZ102030', 'ip': '10.10.10.25', 'uptime': '01:20:15'},
      {'id': '2', 'name': 'FZ405060', 'ip': '10.10.10.30', 'uptime': '00:45:10'},
      {'id': '3', 'name': 'ahmed_net', 'ip': '10.10.10.55', 'uptime': '03:10:00'},
    ];
  }

  Future<bool> createVoucher(String username, String password, int price) async {
    // هنا بنحاكي إننا عملنا كارت في الراوتر
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }
}
