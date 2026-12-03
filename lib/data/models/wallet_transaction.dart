class WalletTransaction {
  final String id;
  final String walletId;
  final String type; // IN / OUT
  final double amount;
  final double commission;
  final double cashChange;
  final String date;
  final String monthKey;

  WalletTransaction({required this.id, required this.walletId, required this.type, required this.amount, required this.commission, required this.cashChange, required this.date, required this.monthKey});

  Map<String, dynamic> toMap() => {'id': id, 'walletId': walletId, 'type': type, 'amount': amount, 'commission': commission, 'cashChange': cashChange, 'date': date, 'monthKey': monthKey};

  factory WalletTransaction.fromMap(Map<dynamic, dynamic> m) => WalletTransaction(
    id: m['id'] ?? '',
    walletId: m['walletId'] ?? '',
    type: m['type'] ?? 'IN',
    amount: (m['amount'] as num?)?.toDouble() ?? 0,
    commission: (m['commission'] as num?)?.toDouble() ?? 0,
    cashChange: (m['cashChange'] as num?)?.toDouble() ?? 0,
    date: m['date'] ?? '',
    monthKey: m['monthKey'] ?? '',
  );
}
