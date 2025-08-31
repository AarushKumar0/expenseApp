// lib/models/budget.dart

class Budget {
  final int? id;
  final String username;
  final double monthlyBudget;
  final double yearlyBudget;

  Budget({
    this.id,
    required this.username,
    required this.monthlyBudget,
    required this.yearlyBudget,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'monthly_budget': monthlyBudget,
        'yearly_budget': yearlyBudget,
      };

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as int?,
      username: map['username'],
      monthlyBudget: (map['monthly_budget'] as num).toDouble(),
      yearlyBudget: (map['yearly_budget'] as num).toDouble(),
    );
  }
}

