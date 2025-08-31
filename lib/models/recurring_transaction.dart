enum RecurringType { expense, income }

class RecurringTransaction {
  final int? id;
  final String username;
  final String category;
  final String? notes;
  final double amount;
  final RecurringType type;
  final DateTime startDate;
  final int intervalDays; // recurrence interval in days, e.g. 30 for monthly

  RecurringTransaction({
    this.id,
    required this.username,
    required this.category,
    this.notes,
    required this.amount,
    required this.type,
    required this.startDate,
    required this.intervalDays,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'category': category,
      'notes': notes,
      'amount': amount,
      'type': type.index,
      'start_date': startDate.toIso8601String(),
      'interval_days': intervalDays,
    };
  }

  factory RecurringTransaction.fromMap(Map<String, dynamic> map) {
    return RecurringTransaction(
      id: map['id'] as int?,
      username: map['username'],
      category: map['category'],
      notes: map['notes'],
      amount: map['amount'],
      type: RecurringType.values[map['type']],
      startDate: DateTime.parse(map['start_date']),
      intervalDays: map['interval_days'],
    );
  }
}
