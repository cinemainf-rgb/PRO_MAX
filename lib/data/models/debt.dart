class Debt {
  String id;
  String name;
  double total;
  double paid;
  String date;
  String dueDate;
  String note;

  Debt({
    required this.id, required this.name, required this.total, required this.paid,
    required this.date, required this.dueDate, required this.note,
  });

  double get remaining => total - paid;
  bool get isPaid => remaining <= 0;

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'total': total, 'paid': paid, 'date': date, 'dueDate': dueDate, 'note': note};
  }

  factory Debt.fromMap(Map<dynamic, dynamic> map) {
    return Debt(
      id: map['id'] ?? '', name: map['name'] ?? '', 
      total: (map['total'] as num?)?.toDouble() ?? 0.0, 
      paid: (map['paid'] as num?)?.toDouble() ?? 0.0, 
      date: map['date'] ?? '', dueDate: map['dueDate'] ?? '', note: map['note'] ?? '',
    );
  }
}
