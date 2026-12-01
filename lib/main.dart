import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/services/db_service.dart';
import 'features/auth/lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تشغيل قاعدة البيانات
  await DbService.init(); 
  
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
      home: const LockScreen(), // يبدأ بشاشة القفل
    );
  }
}
