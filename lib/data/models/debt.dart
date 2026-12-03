class Debt {
  final String id;
  final String customerName;
  final String customerPhone;
  final double total;
  final double paid;
  final String date;
  final String status;

  Debt({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.total,
    required this.paid,
    required this.date,
    this.status = 'OPEN',
  });

  double get remaining => total - paid;

  Map<String, dynamic> toMap() => {
        'id': id,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'total': total,
        'paid': paid,
        'date': date,
        'status': status,
      };

  factory Debt.fromMap(Map<dynamic, dynamic> m) => Debt(
        id: m['id']?.toString() ?? '',
        customerName: m['customerName']?.toString() ?? '',
        customerPhone: m['customerPhone']?.toString() ?? '',
        total: (m['total'] as num?)?.toDouble() ?? 0,
        paid: (m['paid'] as num?)?.toDouble() ?? 0,
        date: m['date']?.toString() ?? '',
        status: m['status']?.toString() ?? 'OPEN',
      );
}
