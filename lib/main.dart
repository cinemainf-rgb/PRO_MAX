import 'package:flutter/material.dart';
import 'core/services/db_service.dart';
import 'core/theme/app_theme.dart';
import 'features/lock/lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DbService.init();
  runApp(const FazlakaPayApp());
}

class FazlakaPayApp extends StatelessWidget {
  const FazlakaPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FAZLAKA PAY',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const LockScreen(),
    );
  }
}
