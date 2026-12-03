import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الكاشير')),
      body: const Center(
        child: Text('شاشة الكاشير (هنبنيها في الخطوة الجاية)', style: TextStyle(color: Colors.white54, fontSize: 16)),
      ),
    );
  }
}
