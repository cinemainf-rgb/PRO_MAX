import 'sale_item.dart';

class Sale {
  String id;
  List<SaleItem> items;
  double total;
  String date;
  String time;
  String payMethod; // 'CASH' أو ID المحفظة

  Sale({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    required this.time,
    required this.payMethod,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((e) => e.toMap()).toList(),
      'total': total,
      'date': date,
      'time': time,
      'payMethod': payMethod,
    };
  }

  factory Sale.fromMap(Map<dynamic, dynamic> map) {
    var itemsList = (map['items'] as List).map((e) => SaleItem.fromMap(e)).toList();
    return Sale(
      id: map['id'] ?? '',
      items: itemsList,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      payMethod: map['payMethod'] ?? 'CASH',
    );
  }
}
