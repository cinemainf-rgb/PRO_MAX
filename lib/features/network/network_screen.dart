import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/network_service.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});
  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final NetworkService _networkService = NetworkService();
  final _ipCtrl = TextEditingController(text: '10.10.10.1');
  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController();

  bool _isConnected = false;
  bool _isLoading = false;
  List<Map<String, dynamic>> _activeUsers = [];
  
  int _selectedPrice = 20;
  int _cardsCount = 1;

  Future<void> _connect() async {
    setState(() => _isLoading = true);
    bool success = await _networkService.connect(_ipCtrl.text, _userCtrl.text, _passCtrl.text);
    if (success) {
      setState(() => _isConnected = true);
      _fetchUsers();
    } else {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل الاتصال'), backgroundColor: AppColors.error));
    }
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final users = await _networkService.getActiveUsers();
    setState(() {
      _activeUsers = users;
      _isLoading = false;
    });
  }

  Future<void> _createCards() async {
    setState(() => _isLoading = true);
    int successCount = 0;
    double totalCost = (_selectedPrice * _cardsCount).toDouble();

    for (int i = 0; i < _cardsCount; i++) {
      String cardUser = 'FZ${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}${i}';
      bool ok = await _networkService.createVoucher(cardUser, cardUser, _selectedPrice);
      if (ok) successCount++;
    }

    if (successCount > 0) {
      // 🌟 الربط السحري: إضافة الفلوس للخزنة
      double currentCash = DbService.getCash();
      await DbService.setCash(currentCash + totalCost);

      // تسجيل الفاتورة في المبيعات
      await DbService.addSale(Sale(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        items: [SaleItem(productId: 'net_card', name: 'بيع $successCount كارت نت', price: _selectedPrice.toDouble(), qty: successCount)],
        total: totalCost,
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        time: DateFormat('HH:mm').format(DateTime.now()),
        payMethod: 'CASH',
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إنشاء $successCount كارت وإضافة $totalCost ج للخزنة ✅'), backgroundColor: AppColors.success));
      }
    }
    
    await _fetchUsers();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected) return _buildLoginView();
    return _buildDashboardView();
  }

  Widget _buildLoginView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('إدارة الشبكة (MikroTik)')),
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

  Widget _buildDashboardView() {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('شبكة المايكروتيك'),
          actions: [
            IconButton(icon: const Icon(Icons.logout, color: AppColors.error), onPressed: () => setState(() => _isConnected = false)),
            IconButton(icon: const Icon(Icons.refresh, color: AppColors.gold), onPressed: _fetchUsers),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            labelColor: AppColors.gold,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [Tab(text: 'المتصلين الآن'), Tab(text: 'إنشاء كروت')],
          ),
        ),
        body: TabBarView(
          children: [
            _buildActiveUsersTab(),
            _buildCreateCardsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveUsersTab() {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.gold));
    if (_activeUsers.isEmpty) return const Center(child: Text('لا يوجد متصلين', style: TextStyle(color: Colors.white54)));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _activeUsers.length,
      itemBuilder: (context, index) {
        final u = _activeUsers[index];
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
                    Text(u['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('IP: ${u['ip']} - وقت: ${u['uptime']}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.logout, color: AppColors.error), onPressed: () {}),
            ],
          ),
        );
      },
    );
  }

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
                      decoration: BoxDecoration(
                        color: _selectedPrice == p ? AppColors.gold : Colors.black26,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('$p', style: TextStyle(color: _selectedPrice == p ? AppColors.background : Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    ),
                  )).toList(),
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
                    child: _isLoading ? const CircularProgressIndicator(color: AppColors.background) : const Text('إنشاء وإضافة للخزنة'),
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
