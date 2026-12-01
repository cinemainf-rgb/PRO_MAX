import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
// import 'features/auth/lock_screen.dart'; // هنفعله في المرحلة الجاية

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // هنا هنعمل تهيئة لـ Hive بعدين لما نبدأ نستخدمه
  
  runApp(const FazlakaMasterApp());
}

class FazlakaMasterApp extends StatelessWidget {
  const FazlakaMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fazlaka Master',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      // هنخلي البداية شاشة بسيطة لحد ما نعمل شاشة القفل
      home: const Scaffold(
        body: Center(
          child: Text(
            'FAZLAKA MASTER\nجاهز للانطلاق! 🚀',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
        ),
      ),
    );
  }
}
