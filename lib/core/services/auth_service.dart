import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _pinKey = 'fazlaka_pin';
  static final _auth = LocalAuthentication();

  static Future<bool> hasPin() async => (await _storage.read(key: _pinKey)) != null;
  static Future<void> setPin(String pin) async => await _storage.write(key: _pinKey, value: pin);
  static Future<bool> checkPin(String pin) async => (await _storage.read(key: _pinKey)) == pin;

  static Future<bool> authenticateBiometric() async {
    try {
      final can = await _auth.canCheckBiometrics;
      if (!can) return false;
      return await _auth.authenticate(
        localizedReason: 'افتح FAZLAKA PAY بالبصمة',
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } catch (_) { return false; }
  }
}
