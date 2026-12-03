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
  bool _canBio = false;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    _hasPin = await AuthService.hasPin();
    _canBio = await AuthService.canBiometric();
    setState(() {});
  }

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
    else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN غير صحيح')));
  }

  Future<void> _tryBio() async {
    if (!_hasPin) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('قم بإنشاء PIN أولا'))); return; }
    if (!_canBio) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا توجد بصمة مسجلة على هذا الجهاز - استخدم PIN'))); return; }
    final ok = await AuthService.authBiometric();
    if (ok) _open();
    else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشلت البصمة - اكتب PIN')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 40),
        Container(width: 84, height: 84, decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(22)), child: const Center(child: Text('F', style: TextStyle(color: AppColors.background, fontSize: 44, fontWeight: FontWeight.bold)))),
        const SizedBox(height: 24),
        const Text('FAZLAKA PAY', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 8),
        const Text('نظام إدارة المحل - كاشير، شبكة، محافظ، مخزون', style: TextStyle(color: Colors.white54, fontSize: 14)),
        const Spacer(),
        Text(_hasPin ? 'أدخل رمز الدخول' : 'أنشئ رمز دخول جديد', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextField(controller: _pin, keyboardType: TextInputType.number, obscureText: true, maxLength: 6, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, letterSpacing: 8), decoration: InputDecoration(labelText: 'PIN', counterText: '', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
        const SizedBox(height: 16),
        SizedBox(height: 52, child: ElevatedButton(onPressed: _tryPin, child: Text(_hasPin ? 'دخول' : 'حفظ PIN ودخول', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: _tryBio, icon: const Icon(Icons.fingerprint, color: AppColors.gold), label: const Text('دخول بالبصمة', style: TextStyle(color: Colors.white)), style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.gold), minimumSize: const Size(double.infinity, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
        const SizedBox(height: 24),
        const Center(child: Text('البيانات محفوظة على جهازك ومشفرة', style: TextStyle(color: Colors.white38, fontSize: 12))),
      ]))),
    );
  }
}
