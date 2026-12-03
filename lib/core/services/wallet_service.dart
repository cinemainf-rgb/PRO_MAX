import 'package:intl/intl.dart';
import '../services/db_service.dart';
import '../../data/models/wallet.dart';
import '../../data/models/wallet_transaction.dart';

class WalletService {
  static const double monthlyOutLimit = 200000;

  static String get _monthKey => DateFormat('yyyy-MM').format(DateTime.now());

  static double get monthlyOutTotal {
    return DbService.getWalletTransactions()
        .where((t) => t.type == 'OUT' && t.monthKey == _monthKey)
        .fold(0.0, (s, t) => s + t.amount);
  }

  static double get monthlyOutRemaining => monthlyOutLimit - monthlyOutTotal;
  static double get monthlyProfit {
    return DbService.getWalletTransactions()
        .where((t) => t.monthKey == _monthKey)
        .fold(0.0, (s, t) => s + t.commission);
  }

  // وارد: تكتب 7070 والعمولة 70 -> محفظة +7070، كاش -7000
  static Future<String?> doIncoming({required Wallet wallet, required double amount, required double commission}) async {
    final cashNeed = amount - commission;
    if (DbService.getCash() < cashNeed) return 'الكاش مش كفاية - في الدرج ${DbService.getCash().toStringAsFixed(0)} بس';
    wallet.balance += amount;
    await DbService.updateWallet(wallet);
    await DbService.setCash(DbService.getCash() - cashNeed);
    final now = DateTime.now();
    await DbService.addWalletTransaction(WalletTransaction(
      id: now.millisecondsSinceEpoch.toString(),
      walletId: wallet.id,
      type: 'IN',
      amount: amount,
      commission: commission,
      cashChange: -cashNeed,
      date: DateFormat('yyyy-MM-dd HH:mm').format(now),
      monthKey: _monthKey,
    ));
    return null;
  }

  // صادر: تكتب 7000 والعمولة 70 -> محفظة -7000، ليميت -7000، كاش +(7000+70)
  static Future<String?> doOutgoing({required Wallet wallet, required double amount, required double commission}) async {
    if (wallet.balance < amount) return 'المحفظة مش كفاية - فيها ${wallet.balance.toStringAsFixed(0)} بس';
    if (monthlyOutTotal + amount > monthlyOutLimit) return 'الليميت خلص - المتبقي ${monthlyOutRemaining.toStringAsFixed(0)}';
    wallet.balance -= amount;
    await DbService.updateWallet(wallet);
    await DbService.addCash(amount + commission);
    final now = DateTime.now();
    await DbService.addWalletTransaction(WalletTransaction(
      id: now.millisecondsSinceEpoch.toString(),
      walletId: wallet.id,
      type: 'OUT',
      amount: amount,
      commission: commission,
      cashChange: amount + commission,
      date: DateFormat('yyyy-MM-dd HH:mm').format(now),
      monthKey: _monthKey,
    ));
    return null;
  }
}
