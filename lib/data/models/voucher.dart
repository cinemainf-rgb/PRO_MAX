class Voucher {
  final String code;
  final int price;
  final String quota;
  final String profileName;
  final String createdDate;
  final int durationDays;
  final String status; // ACTIVE / STOPPED

  Voucher({required this.code, required this.price, required this.quota, required this.profileName, required this.createdDate, required this.durationDays, this.status = 'ACTIVE'});

  Map<String, dynamic> toMap() => {'code': code, 'price': price, 'quota': quota, 'profileName': profileName, 'createdDate': createdDate, 'durationDays': durationDays, 'status': status};

  factory Voucher.fromMap(Map<dynamic, dynamic> m) => Voucher(
    code: m['code'] ?? '',
    price: (m['price'] as num?)?.toInt() ?? 0,
    quota: m['quota'] ?? '',
    profileName: m['profileName'] ?? '',
    createdDate: m['createdDate'] ?? '',
    durationDays: (m['durationDays'] as num?)?.toInt() ?? 0,
    status: m['status'] ?? 'ACTIVE',
  );

  bool get isExpired {
    try {
      final created = DateTime.parse(createdDate);
      return DateTime.now().difference(created).inDays >= durationDays;
    } catch (_) { return false; }
  }
}
