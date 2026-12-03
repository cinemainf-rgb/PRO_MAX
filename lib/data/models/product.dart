class Product {
  final String id;
  final String name;
  final String barcode;
  final double buyPrice;
  final double sellPrice;
  int qty;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.buyPrice,
    required this.sellPrice,
    required this.qty,
    this.barcode = '',
    this.category = 'عام',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'barcode': barcode,
    'buyPrice': buyPrice,
    'sellPrice': sellPrice,
    'qty': qty,
    'category': category,
  };

  factory Product.fromMap(Map<dynamic, dynamic> m) => Product(
    id: m['id'] ?? '',
    name: m['name'] ?? '',
    barcode: m['barcode'] ?? '',
    buyPrice: (m['buyPrice'] as num?)?.toDouble() ?? 0,
    sellPrice: (m['sellPrice'] as num?)?.toDouble() ?? 0,
    qty: (m['qty'] as num?)?.toInt() ?? 0,
    category: m['category'] ?? 'عام',
  );
}
