import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class NetworkScreen extends StatelessWidget {
  const NetworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('إدارة الشبكة (MikroTik)')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.router, size: 80, color: AppColors.gold),
            SizedBox(height: 16),
            Text('شاشة المايكروتيك والكروت\nهتتعمل هنا', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
