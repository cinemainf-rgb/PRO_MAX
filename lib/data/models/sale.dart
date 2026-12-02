import 'sale_item.dart';

class Sale {
  final String id;
  final List<SaleItem> items;
  final double total;
  final String date;
  final String time;
  final String payMethod;

  Sale({required this.id, required this.items, required this.total, required this.date, required this.time, required this.payMethod});

  Map<String, dynamic> toMap() => {
    'id': id,
    'items': items.map((e) => e.toMap()).toList(),
    'total': total,
    'date': date,
    'time': time,
    'payMethod': payMethod,
  };

  factory Sale.fromMap(Map<dynamic, dynamic> map) => Sale(
    id: map['id'] ?? '',
    items: (map['items'] as List<dynamic>? ?? []).map((e) => SaleItem.fromMap(Map<dynamic, dynamic>.from(e as Map))).toList(),
    total: (map['total'] as num?)?.toDouble() ?? 0,
    date: map['date'] ?? '',
    time: map['time'] ?? '',
    payMethod: map['payMethod'] ?? 'CASH',
  );
}
