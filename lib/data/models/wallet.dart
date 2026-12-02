class Wallet {
  final String id;
  final String name;
  final String type;
  final String phone;
  double balance;
  final double limit;
  final double used;
  final String monthKey;

  Wallet({required this.id, required this.name, required this.type, required this.phone, required this.balance, required this.limit, required this.used, required this.monthKey});

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'type': type, 'phone': phone, 'balance': balance, 'limit': limit, 'used': used, 'monthKey': monthKey};

  factory Wallet.fromMap(Map<dynamic, dynamic> map) => Wallet(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    type: map['type'] ?? 'wallet',
    phone: map['phone'] ?? '',
    balance: (map['balance'] as num?)?.toDouble() ?? 0,
    limit: (map['limit'] as num?)?.toDouble() ?? 0,
    used: (map['used'] as num?)?.toDouble() ?? 0,
    monthKey: map['monthKey'] ?? '',
  );
}
