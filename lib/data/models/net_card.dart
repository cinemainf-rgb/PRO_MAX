class NetCard {
  final String id;
  final String username;
  final String password;
  final double price;
  final String duration; // '3d' أو '15d' أو '30d'
  final String createdAt; // تاريخ الإنشاء
  final String expiresAt; // تاريخ الانتهاء (للمقارنة)
  bool isDeleted; // عشان لما تقف تفضل موجودة وتدوس حذف

  NetCard({
    required this.id, required this.username, required this.password,
    required this.price, required this.duration, required this.createdAt,
    required this.expiresAt, this.isDeleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id, 'username': username, 'password': password,
      'price': price, 'duration': duration, 'createdAt': createdAt,
      'expiresAt': expiresAt, 'isDeleted': isDeleted,
    };
  }

  factory NetCard.fromMap(Map<dynamic, dynamic> map) {
    return NetCard(
      id: map['id'] ?? '', username: map['username'] ?? '', password: map['password'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0, duration: map['duration'] ?? '',
      createdAt: map['createdAt'] ?? '', expiresAt: map['expiresAt'] ?? '',
      isDeleted: map['isDeleted'] ?? false,
    );
  }
}
