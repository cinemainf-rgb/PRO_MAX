import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_service.dart';
import '../main_nav/main_nav_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pin = TextEditingController();
  bool _hasPin = false;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async { _hasPin = await AuthService.hasPin(); setState(() {}); }

  void _open() => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavScreen()));

  Future<void> _tryPin() async {
    if (!_hasPin) {
      if (_pin.text.length < 4) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN لازم 4 ارقام على الاقل'))); return; }
      await AuthService.setPin(_pin.text);
      _open();
      return;
    }
    final ok = await AuthService.checkPin(_pin.text);
    if (ok) _open();
    else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN غلط')));
  }

  Future<void> _tryBio() async {
    final ok = await AuthService.authBiometric();
    if (ok && _hasPin) _open();
    else if (ok && !_hasPin) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اعمل PIN الأول مرة واحدة')));
    else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('البصمة فشلت')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: AppColors.background, body: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.lock, color: AppColors.gold, size: 64),
      const SizedBox(height: 16),
      const Text('FAZLAKA PAY', style: TextStyle(color: AppColors.gold, fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(_hasPin ? 'اكتب PIN' : 'اعمل PIN جديد - اول مرة', style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 24),
      TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: true, maxLength: 6, decoration: const InputDecoration(labelText: 'PIN', counterText: '')),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _tryPin, child: Text(_hasPin ? 'دخول' : 'حفظ PIN ودخول'))),
      const SizedBox(height: 12),
      TextButton.icon(onPressed: _tryBio, icon: const Icon(Icons.fingerprint), label: const Text('دخول بالبصمة')),
    ])));
  }
}
