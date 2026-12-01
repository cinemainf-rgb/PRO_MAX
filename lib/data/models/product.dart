class Product {
  String id;
  String name;
  double buyPrice;
  double sellPrice;
  int qty;
  String barcode;

  Product({
    required this.id,
    required this.name,
    required this.buyPrice,
    required this.sellPrice,
    required this.qty,
    this.barcode = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
      'qty': qty,
      'barcode': barcode,
    };
  }

  factory Product.fromMap(Map<dynamic, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      buyPrice: (map['buyPrice'] as num?)?.toDouble() ?? 0.0,
      sellPrice: (map['sellPrice'] as num?)?.toDouble() ?? 0.0,
      qty: map['qty'] ?? 0,
      barcode: map['barcode'] ?? '',
    );
  }
}
