import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../data/models/operation.dart';
import '../../data/models/net_card.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});
  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  bool _isConnected = false;
  final _ipCtrl = TextEditingController(text: '10.10.10.1');
  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController();

  int _selectedPrice = 20;
  int _cardsCount = 1;
  bool _isLoading = false;

  // دالة الاتصال بالراوتر (محاكاة)
  Future<void> _connect() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1)); // محاكاة وقت الاتصال
    setState(() {
      _isConnected = true;
      _isLoading = false;
    });
  }

  // دالة إنشاء الكروت
  Future<void> _createCards() async {
    setState(() => _isLoading = true);
    double totalCost = (_selectedPrice * _cardsCount).toDouble();
    
    // تحديد المدة بناءً على السعر
    String duration = '30d';
    if (_selectedPrice == 20) duration = '3d';
    if (_selectedPrice == 50) duration = '15d';

    for (int i = 0; i < _cardsCount; i++) {
      String cardUser = 'FZ${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}${i}';
      
      // حفظ الكارت في الداتابيز
      final card = NetCard(
        id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
        username: cardUser,
        password: cardUser,
        price: _selectedPrice.toDouble(),
        duration: duration,
        createdAt: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
        expiresAt: '', // هنحسبها بعدين لما نضيف منطق الوقت
      );
      await DbService.saveNetCard(card);
    }

    // 🌟 الربط المالي: زيادة الخزنة وتسجيل العملية
    double currentCash = DbService.getCash();
    await DbService.setCash(currentCash + totalCost);

    final op = Operation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      section: 'NETWORK',
      type: 'SALE',
      description: 'بيع $_cardsCount كارت نت فئة $_selectedPrice',
      amount: totalCost,
      fee: totalCost, // الربح هنا هو سعر الكارت
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      time: DateFormat('HH:mm').format(DateTime.now()),
      monthKey: DbService.getCurrentMonthKey(),
      referenceId: 'NETWORK',
    );
    await DbService.addOperation(op);

    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إنشاء $_cardsCount كارت وإضافة $totalCost ج للخزنة ✅'), backgroundColor: AppColors.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected) return _buildLoginView();
    return _buildCreateCardsView();
  }

  Widget _buildLoginView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('إدارة الشبكة')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.router, size: 80, color: AppColors.gold),
            const SizedBox(height: 32),
            TextField(controller: _ipCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Server IP')),
            const SizedBox(height: 16),
            TextField(controller: _userCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم المستخدم')),
            const SizedBox(height: 16),
            TextField(controller: _passCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'كلمة السر')),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _connect,
                child: _isLoading ? const CircularProgressIndicator(color: AppColors.background) : const Text('دخول / CONNECT'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCreateCardsView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('شبكة المايكروتيك'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: () => setState(() => _isConnected = false),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                const Text('اختر فئة الكارت', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [20, 50, 100, 200].map((p) => GestureDetector(
                    onTap: () => setState(() => _selectedPrice = p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedPrice == p ? AppColors.gold : Colors.black26,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('$p', style: TextStyle(color: _selectedPrice == p ? AppColors.background : Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedPrice == 20 ? 'المدة: 3 أيام' : (_selectedPrice == 50 ? 'المدة: 15 يوم' : 'المدة: شهر'),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('عدد الكروت:', style: TextStyle(color: Colors.white, fontSize: 16)),
                    Row(
                      children: [
                        IconButton(icon: const Icon(Icons.remove_circle, color: AppColors.error), onPressed: () { if (_cardsCount > 1) setState(() => _cardsCount--); }),
                        Text('$_cardsCount', style: const TextStyle(color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.bold)),
                        IconButton(icon: const Icon(Icons.add_circle, color: AppColors.success), onPressed: () => setState(() => _cardsCount++)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _createCards,
                    child: _isLoading ? const CircularProgressIndicator(color: AppColors.background) : Text('إنشاء (${_selectedPrice * _cardsCount} ج) وإضافة للخزنة'),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
