import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _pinKey = 'fazlaka_pin_hash';
  static final _auth = LocalAuthentication();

  static Future<bool> hasPin() async => (await _storage.read(key: _pinKey)) != null;
  static Future<void> setPin(String pin) async {
    final hash = sha256.convert(utf8.encode('fazlaka_$pin')).toString();
    await _storage.write(key: _pinKey, value: hash);
  }
  static Future<bool> checkPin(String pin) async {
    final saved = await _storage.read(key: _pinKey);
    if (saved == null) return false;
    return sha256.convert(utf8.encode('fazlaka_$pin')).toString() == saved;
  }
  static Future<bool> canBiometric() async {
    try { return await _auth.canCheckBiometrics; } catch (_) { return false; }
  }
  static Future<bool> authBiometric() async {
    try {
      return await _auth.authenticate(localizedReason: 'افتح FAZLAKA PAY بالبصمة', options: const AuthenticationOptions(biometricOnly: true));
    } catch (_) { return false; }
  }
}
