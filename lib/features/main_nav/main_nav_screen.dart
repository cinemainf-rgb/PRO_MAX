import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

// شاشات مؤقتة (Placeholders) لحد ما نكتب الكود بتاعها في المراحل الجاية
class DashboardScreen extends StatelessWidget { const DashboardScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('الرئيسية', style: TextStyle(color: Colors.white)))); }
class PosScreen extends StatelessWidget { const PosScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('الكاشير', style: TextStyle(color: Colors.white)))); }
class NetworkScreen extends StatelessWidget { const NetworkScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('الشبكة', style: TextStyle(color: Colors.white)))); }
class SettingsScreen extends StatelessWidget { const SettingsScreen({super.key}); @override Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('الإعدادات', style: TextStyle(color: Colors.white)))); }

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});
  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [
    DashboardScreen(),
    PosScreen(),
    NetworkScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'الكاشير'),
          BottomNavigationBarItem(icon: Icon(Icons.router), label: 'الشبكة'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'المزيد'),
        ],
      ),
    );
  }
}
