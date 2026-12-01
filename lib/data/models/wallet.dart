class Wallet {
  String id;
  String name;
  String type;
  String phone;
  double balance;
  double limit;
  double used;
  String monthKey;

  Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.phone,
    required this.balance,
    required this.limit,
    required this.used,
    required this.monthKey,
  });

  bool get hasLimit => limit > 0;
  double get remaining => hasLimit ? limit - used : 999999999;

  Map<String, dynamic> toMap() {
    return {
      'id': id, 'name': name, 'type': type, 'phone': phone,
      'balance': balance, 'limit': limit, 'used': used, 'monthKey': monthKey,
    };
  }

  factory Wallet.fromMap(Map<dynamic, dynamic> map) {
    return Wallet(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      phone: map['phone'] ?? '',
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      limit: (map['limit'] as num?)?.toDouble() ?? 0.0,
      used: (map['used'] as num?)?.toDouble() ?? 0.0,
      monthKey: map['monthKey'] ?? '',
    );
  }
}
