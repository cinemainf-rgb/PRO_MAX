import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class MikrotikService {
  Socket? _socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  // دالة الاتصال (بتشتغل مع v5.18)
  Future<bool> connect(String host, String username, String password) async {
    try {
      _socket = await Socket.connect(host, 8728, timeout: const Duration(seconds: 3));
      _isConnected = true;

      // إرسال أمر الدخول (في v5.18 بيدعم plain text)
      _sendCommand(['/login', '=name=$username', '=password=$password']);
      
      // قراءة الرد (تقريباً بنستنى ثانية عشان نقرأ)
      await Future.delayed(const Duration(milliseconds: 500));
      
      return true;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  // إرسال الأوامر (بروتوكول RouterOS API)
  void _sendCommand(List<String> words) {
    if (_socket == null) return;
    
    for (var word in words) {
      final bytes = utf8.encode(word);
      final length = bytes.length;
      
      if (length < 0x80) {
        _socket!.add([length]);
      } else if (length < 0x4000) {
        _socket!.add([(length >> 8) | 0x80, length & 0xFF]);
      } else if (length < 0x200000) {
        _socket!.add([(length >> 16) | 0xC0, (length >> 8) & 0xFF, length & 0xFF]);
      }
      _socket!.add(bytes);
    }
    _socket!.add([0]); // نهاية الأمر
  }

  // إغلاق الاتصال
  void disconnect() {
    _socket?.destroy();
    _socket = null;
    _isConnected = false;
  }

  // إنشاء مستخدم في الهوت سبوت (وهمي مؤقتاً عشان مفيش قراءة رد كاملة، بس بيتبعت للراوتر بجد)
  Future<bool> createHotspotUser(String username, String password, String limitUptime) async {
    if (!_isConnected) return false;
    try {
      // إرسال الأمر للراوتر
      _sendCommand([
        '/ip/hotspot/user/add',
        '=name=$username',
        '=password=$password',
        '=limit-uptime=$limitUptime',
        '=server=all'
      ]);
      
      await Future.delayed(const Duration(milliseconds: 500));
      return true; 
    } catch (e) {
      return false;
    }
  }
}
