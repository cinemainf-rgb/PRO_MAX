class Wallet {
  final String id;
  String name;
  String type;
  String phone;
  double balance;       // الرصيد الفعلي
  double monthlyLimit;  // الحد الأقصى للصادر (مثلاً 200000)
  double usedLimit;     // المبلغ اللي اتسحب منه الشهر ده
  String limitMonthKey; // عشان نعرف نصفر الليمت كل شهر (مثلاً "12-2026")

  Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.phone,
    required this.balance,
    required this.monthlyLimit,
    required this.usedLimit,
    required this.limitMonthKey,
  });

  // الليمت المتبقي
  double get remainingLimit => monthlyLimit > 0 ? (monthlyLimit - usedLimit) : 999999999;

  Map<String, dynamic> toMap() {
    return {
      'id': id, 'name': name, 'type': type, 'phone': phone,
      'balance': balance, 'monthlyLimit': monthlyLimit,
      'usedLimit': usedLimit, 'limitMonthKey': limitMonthKey,
    };
  }

  factory Wallet.fromMap(Map<dynamic, dynamic> map) {
    return Wallet(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      phone: map['phone'] ?? '',
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      monthlyLimit: (map['monthlyLimit'] as num?)?.toDouble() ?? 0.0,
      usedLimit: (map['usedLimit'] as num?)?.toDouble() ?? 0.0,
      limitMonthKey: map['limitMonthKey'] ?? '',
    );
  }
}
