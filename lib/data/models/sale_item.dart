class SaleItem {
  final String productId;
  final String name;
  final double price;
  final int qty;

  SaleItem({required this.productId, required this.name, required this.price, required this.qty});

  Map<String, dynamic> toMap() => {'productId': productId, 'name': name, 'price': price, 'qty': qty};

  factory SaleItem.fromMap(Map<dynamic, dynamic> map) => SaleItem(
    productId: map['productId'] ?? '',
    name: map['name'] ?? '',
    price: (map['price'] as num?)?.toDouble() ?? 0,
    qty: (map['qty'] as num?)?.toInt() ?? 0,
  );
}
