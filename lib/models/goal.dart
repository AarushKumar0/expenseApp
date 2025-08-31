class Goal {
  final int? id;
  final String username;
  final String name;
  final double targetAmount;
  final double currentAmount; // How much saved so far
  final DateTime targetDate;

  Goal({
    this.id,
    required this.username,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0,
    required this.targetDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'target_date': targetDate.toIso8601String(),
    };
  }

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'] as int?,
      username: map['username'],
      name: map['name'],
      targetAmount: map['target_amount'],
      currentAmount: map['current_amount'],
      targetDate: DateTime.parse(map['target_date']),
    );
  }
}
