// lib/models/salary.dart

class Salary {
  final int? id;
  final String username;
  final double monthlySalary;
  final double yearlySalary;

  Salary({
    this.id,
    required this.username,
    required this.monthlySalary,
    required this.yearlySalary,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'monthly_salary': monthlySalary,
        'yearly_salary': yearlySalary,
      };

  factory Salary.fromMap(Map<String, dynamic> map) {
    return Salary(
      id: map['id'] as int?,
      username: map['username'],
      monthlySalary: (map['monthly_salary'] as num).toDouble(),
      yearlySalary: (map['yearly_salary'] as num).toDouble(),
    );
  }
}
