class Operation {
  final String id;
  final String section; // القسم: 'WALLET' أو 'NETWORK' أو 'STOCK' أو 'EXPENSE'
  final String type;    // النوع: 'IN' (وارد) أو 'OUT' (صادر) أو 'SALE' (بيع)
  final String description;
  final double amount;  // المبلغ الأساسي
  final double fee;     // العمولة أو الربح (عشان نحسب أرباح كل قسم لوحده)
  final String date;    // التاريخ (يوم/شهر/سنة)
  final String time;
  final String monthKey; // (مثلاً "12-2026") عشان التقفيل الشهري
  final String referenceId; // ID المحفظة أو المنتج اللي العملية مرتبطة بيه

  Operation({
    required this.id,
    required this.section,
    required this.type,
    required this.description,
    required this.amount,
    required this.fee,
    required this.date,
    required this.time,
    required this.monthKey,
    required this.referenceId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id, 'section': section, 'type': type, 'description': description,
      'amount': amount, 'fee': fee, 'date': date, 'time': time,
      'monthKey': monthKey, 'referenceId': referenceId,
    };
  }

  factory Operation.fromMap(Map<dynamic, dynamic> map) {
    return Operation(
      id: map['id'] ?? '',
      section: map['section'] ?? '',
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      fee: (map['fee'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      monthKey: map['monthKey'] ?? '',
      referenceId: map['referenceId'] ?? '',
    );
  }
}
