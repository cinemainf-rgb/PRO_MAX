import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/mikrotik_service.dart';
import '../../core/services/printer_service.dart';
import '../../data/models/operation.dart';
import '../../data/models/net_card.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});
  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final MikrotikService _mikrotik = MikrotikService();
  
  bool _isConnected = false;
  bool _isLoading = false;
  String _connectionStatus = 'غير متصل';
  
  final _ipCtrl = TextEditingController(text: '10.10.10.1');
  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController();

  int _selectedPrice = 20;
  int _cardsCount = 1;
  List<NetCard> _myCards = [];

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  void _loadCards() {
    setState(() {
      _myCards = DbService.getNetCards().where((c) => !c.isDeleted).toList();
    });
  }

  // الاتصال الحقيقي بالراوتر
  Future<void> _connect() async {
    setState(() {
      _isLoading = true;
      _connectionStatus = 'جاري الاتصال...';
    });

    bool success = await _mikrotik.connect(_ipCtrl.text, _userCtrl.text, _passCtrl.text);

    setState(() {
      _isLoading = false;
      _isConnected = success;
      _connectionStatus = success ? 'متصل بنجاح' : 'فشل الاتصال (تأكد من كلمة السر)';
    });

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل الاتصال بالراوتر، تأكد من الـ IP والباسورد'), backgroundColor: AppColors.error));
    }
  }

  // إنشاء كروت أرقام فقط بدون حروف
  Future<void> _createCards() async {
    setState(() => _isLoading = true);
    double totalCost = (_selectedPrice * _cardsCount).toDouble();
    
    String duration = '30d';
    if (_selectedPrice == 20) duration = '3d';
    if (_selectedPrice == 50) duration = '15d';

    for (int i = 0; i < _cardsCount; i++) {
      // توليد رقم عشوائي (أرقام فقط)
      String cardUser = Random().nextInt(99999999).toString();
      String cardPass = ''; // باسورد فاضي زي ما طلبت
      
      // محاولة إرسال الكارت للراوتر
      await _mikrotik.createHotspotUser(cardUser, cardPass, duration);

      final card = NetCard(
        id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
        username: cardUser,
        password: cardPass,
        price: _selectedPrice.toDouble(),
        duration: duration,
        createdAt: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
        expiresAt: '', 
      );
      await DbService.saveNetCard(card);
    }

    // إضافة المبلغ للخزنة وتسجيل العملية
    double currentCash = DbService.getCash();
    await DbService.setCash(currentCash + totalCost);

    final op = Operation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      section: 'NETWORK',
      type: 'SALE',
      description: 'بيع $_cardsCount كارت نت فئة $_selectedPrice',
      amount: totalCost,
      fee: totalCost, 
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      time: DateFormat('HH:mm').format(DateTime.now()),
      monthKey: DbService.getCurrentMonthKey(),
      referenceId: 'NETWORK',
    );
    await DbService.addOperation(op);

    _loadCards();
    setState(() => _isLoading = false);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إنشاء $_cardsCount كارت وإضافة $totalCost ج للخزنة ✅'), backgroundColor: AppColors.success));
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected) return _buildLoginView();
    return _buildMainView();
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
            ),
            if (_isLoading) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_connectionStatus, style: const TextStyle(color: AppColors.goldLight))),
          ],
        ),
      ),
    );
  }

  Widget _buildMainView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('شبكة المايكروتيك'),
        actions: [
          IconButton(icon: const Icon(Icons.logout, color: AppColors.error), onPressed: () { _mikrotik.disconnect(); setState(() => _isConnected = false); }),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. كارت إنشاء الكروت
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  Text('حالة الاتصال: $_connectionStatus', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                  const Divider(color: Colors.white24, height: 24),
                  const Text('اختر فئة الكارت', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [20, 50, 100, 200].map((p) => GestureDetector(
                      onTap: () => setState(() => _selectedPrice = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(color: _selectedPrice == p ? AppColors.gold : Colors.black26, borderRadius: BorderRadius.circular(12)),
                        child: Text('$p', style: TextStyle(color: _selectedPrice == p ? AppColors.background : Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(_selectedPrice == 20 ? 'المدة: 3 أيام' : (_selectedPrice == 50 ? 'المدة: 15 يوم' : 'المدة: شهر'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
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
                      child: _isLoading ? const CircularProgressIndicator(color: AppColors.background) : Text('إنشاء (${_selectedPrice * _cardsCount} ج) وخصم'),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // 2. قائمة الكروت
            const Text('الكروت التي تم إنشاؤها (المحلية)', style: TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (_myCards.isEmpty)
              const Text('لا يوجد كروت', style: TextStyle(color: Colors.white54))
            else
              ..._myCards.map((c) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_password, color: AppColors.goldLight),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('User: ${c.username}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Pass: ${c.password.isEmpty ? "بدون" : c.password} | ${c.price} ج', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ])),
                    // زرار الطباعة
                    IconButton(
                      icon: const Icon(Icons.print, color: Colors.blueAccent),
                      onPressed: () async {
                        await PrinterService.printNetCard(
                          username: c.username, 
                          password: c.password, 
                          duration: c.duration == '3d' ? '3 أيام' : (c.duration == '15d' ? '15 يوم' : 'شهر'), 
                          price: c.price
                        );
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('جاري إرسال الكارت للطابعة...')));
                      },
                    ),
                    // زرار الحذف
                    IconButton(icon: const Icon(Icons.delete, color: AppColors.error), onPressed: () async {
                      c.isDeleted = true;
                      await DbService.saveNetCard(c);
                      _loadCards();
                    }),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }
}
