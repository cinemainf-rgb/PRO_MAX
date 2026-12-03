import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../data/models/wallet.dart';
import '../../data/models/operation.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});
  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  List<Wallet> _wallets = [];
  double _cash = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _wallets = DbService.getWallets();
      _cash = DbService.getCash();
    });
  }

  double get _totalWalletsBalance => _wallets.fold(0.0, (sum, w) => sum + w.balance);
  double get _totalAssets => _cash + _totalWalletsBalance;

  // ================= إضافة محفظة جديدة =================
  void _showAddWalletDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final limitCtrl = TextEditingController(text: '200000'); // ليمت افتراضي
    final balanceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('إضافة محفظة', style: TextStyle(color: AppColors.gold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم المحفظة (فودافون، انستا...)')),
              TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'رقم المحفظة')),
              TextField(controller: balanceCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي (لو فيه)')),
              TextField(controller: limitCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'الليمت الشهري للصادر')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              final newWallet = Wallet(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text,
                type: 'wallet',
                phone: phoneCtrl.text,
                balance: double.tryParse(balanceCtrl.text) ?? 0,
                monthlyLimit: double.tryParse(limitCtrl.text) ?? 200000,
                usedLimit: 0,
                limitMonthKey: DbService.getCurrentMonthKey(),
              );
              await DbService.saveWallet(newWallet);
              _loadData();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('حفظ'),
          )
        ],
      ),
    );
  }

  // ================= إدارة العمليات (وارد / صادر) =================
  void _showTransactionDialog(Wallet wallet, bool isIn) {
    final amountCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '0');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(isIn ? 'إضافة وارد (تحويل لك)' : 'إضافة صادر (تحويل منك)', style: TextStyle(color: isIn ? AppColors.success : AppColors.error, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المحفظة: ${wallet.name}', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: amountCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'المبلغ (الإجمالي)')),
            TextField(controller: feeCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'العمولة (الربح)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: isIn ? AppColors.success : AppColors.error),
            onPressed: () async {
              double amount = double.tryParse(amountCtrl.text) ?? 0;
              double fee = double.tryParse(feeCtrl.text) ?? 0;
              if (amount <= 0) return;

              String? error = await _processTransaction(wallet, isIn, amount, fee);
              
              if (error != null) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: AppColors.error));
              } else {
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('تأكيد'),
          )
        ],
      ),
    );
  }

  // 🌟 دي أهم دالة في البرنامج (المنطق المحاسبي اللي إنت شرحته)
  Future<String?> _processTransaction(Wallet wallet, bool isIn, double amount, double fee) async {
    // 1. التأكد من الليمت (لو صادر)
    if (!isIn) {
      if (amount > wallet.remainingLimit) return 'تجاوزت الليمت الشهري المتاح للمحفظة!';
      if (amount > wallet.balance) return 'رصيد المحفظة لا يكفي!';
    }

    // 2. الحسابات
    double newWalletBalance = wallet.balance;
    double newCashBalance = _cash;
    double newUsedLimit = wallet.usedLimit;

    if (isIn) {
      // وارد (العميل حوللك 7070، عمولة 70)
      // المحفظة تزيد (المبلغ)
      // الخزنة تقل (المبلغ - العمولة) = 7000
      newWalletBalance += amount;
      newCashBalance -= (amount - fee);
    } else {
      // صادر (العميل حول منه 7000، عمولة 70)
      // المحفظة تقل (المبلغ)
      // الليمت يزيد استهلاكه (المبلغ)
      // الخزنة تزيد (المبلغ + العمولة) = 7070
      newWalletBalance -= amount;
      newUsedLimit += amount;
      newCashBalance += (amount + fee);
    }

    // 3. حفظ التعديلات
    wallet.balance = newWalletBalance;
    wallet.usedLimit = newUsedLimit;
    await DbService.saveWallet(wallet);
    await DbService.setCash(newCashBalance);

    // 4. تسجيل العملية في السجل
    final op = Operation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      section: 'WALLET',
      type: isIn ? 'IN' : 'OUT',
      description: '${isIn ? "وارد" : "صادر"} ${wallet.name}',
      amount: amount,
      fee: fee,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      time: DateFormat('HH:mm').format(DateTime.now()),
      monthKey: DbService.getCurrentMonthKey(),
      referenceId: wallet.id,
    );
    await DbService.addOperation(op);

    _loadData();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: 'ج', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المحافظ والخزنة')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.gold,
        onPressed: _showAddWalletDialog,
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: Column(
        children: [
          // كارت الإجمالي
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF164A45), AppColors.card]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('إجمالي الأصول (كاش + محافظ)', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Text(formatter.format(_totalAssets), style: const TextStyle(color: AppColors.goldLight, fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMiniStat('الخزنة (كاش)', _cash),
                    _buildMiniStat('المحافظ', _totalWalletsBalance),
                  ],
                )
              ],
            ),
          ),
          
          // قائمة المحافظ
          Expanded(
            child: _wallets.isEmpty
                ? const Center(
                    child: Text('لا يوجد محافظ مضافة\nاضغط على + لإضافة محفظة جديدة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 16)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _wallets.length,
                    itemBuilder: (context, index) {
                      final w = _wallets[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(backgroundColor: AppColors.primary, child: Icon(Icons.account_balance_wallet, color: AppColors.goldLight)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(w.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                      Text(w.phone, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Text(formatter.format(w.balance), style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 18)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // شريط الليمت
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('المتبقي من الليمت: ${formatter.format(w.remainingLimit)}', style: TextStyle(color: w.remainingLimit < 20000 ? AppColors.error : AppColors.textSecondary, fontSize: 11)),
                                Text('الاستهلاك: ${w.usedLimit.toInt()}', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // أزرار العمليات
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success.withOpacity(0.2), foregroundColor: AppColors.success, elevation: 0),
                                    onPressed: () => _showTransactionDialog(w, true),
                                    child: const Text('وارد'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error.withOpacity(0.2), foregroundColor: AppColors.error, elevation: 0),
                                    onPressed: () => _showTransactionDialog(w, false),
                                    child: const Text('صادر'),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String title, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        Text(NumberFormat.currency(symbol: 'ج', decimalDigits: 0).format(amount), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
