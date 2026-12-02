import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../dashboard/dashboard_screen.dart';
import '../pos/pos_screen.dart';
import '../network/network_screen.dart';
import '../settings/settings_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});
  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _i = 0;
  final _pages = const [DashboardScreen(), PosScreen(), NetworkScreen(), SettingsScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_i],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _i,
        onTap: (v) => setState(() => _i = v),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'لوحة'),
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'كاشير'),
          BottomNavigationBarItem(icon: Icon(Icons.wifi), label: 'شبكة'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'المزيد'),
        ],
      ),
    );
  }
}
