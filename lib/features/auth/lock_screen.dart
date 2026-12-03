import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../main_nav/main_nav_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = "";
  bool _isError = false;

  Future<void> _authenticateBiometrics() async {
    final LocalAuthentication auth = LocalAuthentication();
    try {
      // 1. التأكد إن الجهاز بيدعم البصمة
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (!canAuthenticate) {
        _showErrorMessage('الجهاز لا يدعم البصمة أو لم يتم تفعيلها من الإعدادات');
        return;
      }

      // 2. طلب البصمة
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'افتح التطبيق باستخدام البصمة',
        options: const AuthenticationOptions(stickyAuth: true, biometricOnly: true),
      );

      if (didAuthenticate) {
        _goHome();
      } else {
        _showErrorMessage('لم يتم التعرف على البصمة، حاول مرة أخرى');
      }
    } on PlatformException catch (e) {
      // هنا هيظهرلك اسم الإيرور الحقيقي لو فيه مشكلة في ملفات الأندرويد
      _showErrorMessage('خطأ في البصمة: ${e.message}');
    } catch (e) {
      _showErrorMessage('حدث خطأ غير متوقع: $e');
    }
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _onKeyPress(String val) {
    if (_pin.length < 4) {
      setState(() {
        _pin += val;
        _isError = false;
      });
    }
    
    if (_pin.length == 4) {
      if (_pin == "1234") { // الباسورد الافتراضي
        _goHome();
      } else {
        HapticFeedback.vibrate();
        setState(() {
          _pin = "";
          _isError = true;
        });
      }
    }
  }

  void _goHome() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            const Icon(Icons.lock_person, size: 80, color: AppColors.gold),
            const SizedBox(height: 20),
            const Text('FAZLAKA MASTER', style: TextStyle(color: AppColors.gold, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 10),
            Text(_isError ? 'الرقم السري غير صحيح' : 'أدخل الرقم السري', style: TextStyle(color: _isError ? Colors.red : Colors.white54, fontSize: 16)),
            const SizedBox(height: 40),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 20, height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < _pin.length ? AppColors.gold : Colors.transparent,
                    border: Border.all(color: _isError ? Colors.red : AppColors.gold, width: 2),
                  ),
                );
              }),
            ),
            const Spacer(),
            
            // الكيبورد
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  for (var row in [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['C', '0', '<']])
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: row.map((btn) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: InkWell(
                            onTap: () {
                              if (btn == 'C') setState(() => _pin = "");
                              else if (btn == '<') {
                                if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
                              } else {
                                _onKeyPress(btn);
                              }
                            },
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              width: 70, height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.card,
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Center(
                                child: btn == '<' 
                                    ? const Icon(Icons.backspace_outlined, color: Colors.white)
                                    : Text(btn, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            
            IconButton(
              icon: const Icon(Icons.fingerprint, size: 50, color: AppColors.gold),
              onPressed: _authenticateBiometrics,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
