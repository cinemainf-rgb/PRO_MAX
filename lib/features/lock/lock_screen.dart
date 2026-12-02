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
  String _pin = '';
  bool _firstTime = false;

  @override
  void initState() { super.initState(); _init(); }

  Future<void> _init() async {
    final has = await AuthService.hasPin();
    setState(() => _firstTime = !has);
    if (has) {
      final ok = await AuthService.authenticateBiometric();
      if (ok && mounted) _open();
    }
  }

  void _open() => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavScreen()));

  void _onKey(String v) async {
    if (v == 'C') { setState(() => _pin = ''); return; }
    if (v == '<') { if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1)); return; }
    if (_pin.length >= 6) return;
    setState(() => _pin += v);
    if (_pin.length == 4 || _pin.length == 6) {
      if (_firstTime) {
        await AuthService.setPin(_pin);
        if (mounted) _open();
      } else {
        final ok = await AuthService.checkPin(_pin);
        if (ok && mounted) _open();
        else setState(() => _pin = '');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            const Icon(Icons.fingerprint, size: 72, color: AppColors.gold),
            const SizedBox(height: 16),
            const Text('FAZLAKA PAY', style: TextStyle(color: AppColors.gold, fontSize: 28, fontWeight: FontWeight.bold)),
            Text(_firstTime ? 'انشئ PIN جديد' : 'ادخل PIN او البصمة', style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(6, (i) => Container(margin: const EdgeInsets.all(6), width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: i < _pin.length ? AppColors.gold : Colors.white24)))),
            const SizedBox(height: 24),
            IconButton(onPressed: () async { final ok = await AuthService.authenticateBiometric(); if (ok && mounted) _open(); }, icon: const Icon(Icons.fingerprint, color: AppColors.gold, size: 48)),
            const Spacer(),
            _keypad(),
          ],
        ),
      ),
    );
  }

  Widget _keypad() {
    final keys = ['1','2','3','4','5','6','7','8','9','C','0','<'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 1.6),
      itemCount: keys.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(onPressed: () => _onKey(keys[i]), child: Text(keys[i], style: const TextStyle(fontSize: 22))),
      ),
    );
  }
}
