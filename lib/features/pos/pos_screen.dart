import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الكاشير (نقطة البيع)')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.point_of_sale, size: 80, color: AppColors.gold),
            SizedBox(height: 16),
            Text('شاشة الكاشير والباركود\nهتتعمل هنا', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
