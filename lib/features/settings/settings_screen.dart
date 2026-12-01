import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المزيد والإعدادات')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.settings, size: 80, color: AppColors.gold),
            const SizedBox(height: 16),
            const Text('شاشة الإعدادات، الطباعة، والنسخ الاحتياطي\nهتتعمل هنا', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 18)),
            
            const SizedBox(height: 40),
            // زرار تجريبي لقفل التطبيق
            ElevatedButton.icon(
              onPressed: () {
                // كود القفل مستقبلاً
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.lock, color: AppColors.background),
              label: const Text('قفل التطبيق'),
            )
          ],
        ),
      ),
    );
  }
}
