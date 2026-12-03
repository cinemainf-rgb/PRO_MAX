import 'package:flutter/material.dart';
import '../dashboard/dashboard_screen.dart';
import '../pos/pos_screen.dart';
import '../network/network_screen.dart';
import '../more/more_screen.dart';
import '../../core/constants/app_colors.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});
  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _i = 0;
  final _pages = const [DashboardScreen(), PosScreen(), NetworkScreen(), MoreScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_i],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _i,
        onTap: (v) => setState(() => _i = v),
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'الكاشير'),
          BottomNavigationBarItem(icon: Icon(Icons.wifi), label: 'الشبكة'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'المزيد'),
        ],
      ),
    );
  }
}
