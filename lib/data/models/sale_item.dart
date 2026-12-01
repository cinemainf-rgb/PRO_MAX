class SaleItem {
  String productId;
  String name;
  double price;
  int qty;

  SaleItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.qty,
  });

  Map<String, dynamic> toMap() {
    return {'productId': productId, 'name': name, 'price': price, 'qty': qty};
  }

  factory SaleItem.fromMap(Map<dynamic, dynamic> map) {
    return SaleItem(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      qty: map['qty'] ?? 0,
    );
  }
}
