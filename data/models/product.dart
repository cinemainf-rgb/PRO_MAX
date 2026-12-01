class Product {
  final String id;
  final String name;
  final double buyPrice;
  final double sellPrice;
  int qty;
  final String barcode;

  Product({
    required this.id, required this.name, required this.buyPrice, 
    required this.sellPrice, required this.qty, this.barcode = '',
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'buyPrice': buyPrice, 
    'sellPrice': sellPrice, 'qty': qty, 'barcode': barcode
  };
}
