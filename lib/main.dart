import 'package:flutter/material.dart';
import 'features/main_nav/main_nav.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FazlakaApp());
}

class FazlakaApp extends StatelessWidget {
  const FazlakaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FAZLAKA PAY',
      home: const MainNav(),
    );
  }
}
