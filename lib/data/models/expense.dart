class Expense {
  String id;
  String type;
  double amount;
  String date;
  String time;
  String note;
  String payFrom;

  Expense({
    required this.id, required this.type, required this.amount,
    required this.date, required this.time, required this.note, required this.payFrom,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'type': type, 'amount': amount, 'date': date, 'time': time, 'note': note, 'payFrom': payFrom};
  }

  factory Expense.fromMap(Map<dynamic, dynamic> map) {
    return Expense(
      id: map['id'] ?? '', type: map['type'] ?? '', 
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0, 
      date: map['date'] ?? '', time: map['time'] ?? '', 
      note: map['note'] ?? '', payFrom: map['payFrom'] ?? 'CASH',
    );
  }
}
