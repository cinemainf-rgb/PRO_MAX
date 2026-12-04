import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/mikrotik_service.dart';
import '../../core/services/printer_service.dart';
import '../../data/models/operation.dart';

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
  
  List<Map<String, dynamic>> _activeUsers = [];
  List<Map<String, dynamic>> _allCards = [];

  Future<void> _connect() async {
    setState(() {
      _isLoading = true;
      _connectionStatus = 'جاري الاتصال...';
    });

    bool success = await _mikrotik.connect(_ipCtrl.text, _userCtrl.text, _passCtrl.text);

    setState(() {
      _isLoading = false;
      _isConnected = success;
      _connectionStatus = success ? 'متصل بنجاح' : 'فشل الاتصال (تأكد من الباسورد)';
    });

    if (success) {
      _fetchData();
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل الاتصال بالراوتر'), backgroundColor: AppColors.error));
    }
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    var active = await _mikrotik.getActiveUsers();
    var all = await _mikrotik.getAllUsers();
    setState(() {
      _activeUsers = active;
      _allCards = all;
      _isLoading = false;
    });
  }

  Future<void> _createCards() async {
    setState(() => _isLoading = true);
    double totalCost = (_selectedPrice * _cardsCount).toDouble();
    
    String duration = '30d';
    if (_selectedPrice == 20) duration = '3d';
    if (_selectedPrice == 50) duration = '15d';

    int successCount = 0;
    for (int i = 0; i < _cardsCount; i++) {
      // توليد رقم عشوائي (4 لـ 8 أرقام)
      String cardUser = Random().nextInt(9999999).toString();
      
      bool ok = await _mikrotik.createHotspotUser(cardUser, '', duration);
      if (ok) successCount++;
    }

    if (successCount > 0) {
      // إضافة الفلوس للخزنة
      double currentCash = DbService.getCash();
      await DbService.setCash(currentCash + totalCost);

      // تسجيل العملية
      final op = Operation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        section: 'NETWORK',
        type: 'SALE',
        description: 'بيع $successCount كارت نت فئة $_selectedPrice',
        amount: totalCost,
        fee: totalCost, 
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        time: DateFormat('HH:mm').format(DateTime.now()),
        monthKey: DbService.getCurrentMonthKey(),
        referenceId: 'NETWORK',
      );
      await DbService.addOperation(op);
      
      _fetchData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إنشاء $successCount كارت حقيقي ✅'), backgroundColor: AppColors.success));
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل إنشاء الكروت، تأكد من اتصال الراوتر'), backgroundColor: AppColors.error));
    }
    
    setState(() => _isLoading = false);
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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('شبكة المايكروتيك'),
          actions: [
            IconButton(icon: const Icon(Icons.refresh, color: AppColors.gold), onPressed: _fetchData),
            IconButton(icon: const Icon(Icons.logout, color: AppColors.error), onPressed: () { _mikrotik.disconnect(); setState(() => _isConnected = false); }),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            labelColor: AppColors.gold,
            unselectedLabelColor: Colors.white54,
            tabs: [Tab(text: 'المتصلين الآن'), Tab(text: 'إنشاء كروت')],
          ),
        ),
        body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
          : TabBarView(
              children: [
                _buildActiveUsersTab(),
                _buildCreateCardsTab(),
              ],
            ),
      ),
    );
  }

  // تاب المتصلين
  Widget _buildActiveUsersTab() {
    if (_activeUsers.isEmpty) {
      return const Center(child: Text('لا يوجد مشتركين متصلين حالياً', style: TextStyle(color: Colors.white54)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _activeUsers.length,
      itemBuilder: (context, index) {
        final user = _activeUsers[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              const Icon(Icons.wifi, color: AppColors.success, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user['name'] ?? 'Unknown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('IP: ${user['address'] ?? ''} - وقت: ${user['uptime'] ?? ''}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: AppColors.error),
                onPressed: () async {
                  if (user['.id'] != null) {
                    await _mikrotik.disconnectUser(user['.id']);
                    _fetchData();
                  }
                },
              )
            ],
          ),
        );
      },
    );
  }

  // تاب إنشاء الكروت
  Widget _buildCreateCardsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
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
                    child: Text('إنشاء وخصم (${_selectedPrice * _cardsCount} ج)'),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          // زرار توصيل الطابعة (لما تحب تطبع)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent.withOpacity(0.2), foregroundColor: Colors.blueAccent, elevation: 0),
            onPressed: () async {
              var devices = await PrinterService.getDevices();
              if (devices.isEmpty) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يوجد طابعات مقترنة بالبلوتوث')));
                return;
              }
              if (!mounted) return;
              // اختيار أول طابعة متاحة كتجربة
              bool ok = await PrinterService.connect(devices[0]['id']);
              if (ok) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الاتصال بالطابعة ✅')));
              }
            },
            icon: const Icon(Icons.bluetooth),
            label: const Text('توصيل الطابعة'),
          )
        ],
      ),
    );
  }
}
