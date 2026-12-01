import 'sale_item.dart';

class Sale {
  final String id;
  final List<SaleItem> items;
  final double total;
  final String date;
  final String time;
  final String payMethod; // CASH, WALLET_ID

  Sale({
    required this.id, required this.items, required this.total, 
    required this.date, required this.time, required this.payMethod,
  });
}
