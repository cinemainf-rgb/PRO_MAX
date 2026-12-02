class Product {
  final String id;
  final String name;
  final double buyPrice;
  final double sellPrice;
  int qty;
  final String barcode;

  Product({required this.id, required this.name, required this.buyPrice, required this.sellPrice, required this.qty, this.barcode = ''});

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'buyPrice': buyPrice, 'sellPrice': sellPrice, 'qty': qty, 'barcode': barcode};

  factory Product.fromMap(Map<dynamic, dynamic> map) => Product(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    buyPrice: (map['buyPrice'] as num?)?.toDouble() ?? 0,
    sellPrice: (map['sellPrice'] as num?)?.toDouble() ?? 0,
    qty: (map['qty'] as num?)?.toInt() ?? 0,
    barcode: map['barcode'] ?? '',
  );
}
