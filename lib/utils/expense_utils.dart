import 'package:flutter/material.dart';
import '../models/expense.dart';

Map<String, double> groupExpensesByDay(List<Expense> expenses) {
  final Map<String, double> grouped = {};
  for (var expense in expenses) {
    final day = expense.date.toIso8601String().substring(0, 10);
    grouped[day] = (grouped[day] ?? 0) + expense.amount;
  }
  return grouped;
}

Map<String, double> groupExpensesByMonth(List<Expense> expenses) {
  final Map<String, double> grouped = {};
  for (var expense in expenses) {
    final month = expense.date.toIso8601String().substring(0, 7);
    grouped[month] = (grouped[month] ?? 0) + expense.amount;
  }
  return grouped;
}

Map<String, double> groupExpensesByYear(List<Expense> expenses) {
  final Map<String, double> grouped = {};
  for (var expense in expenses) {
    final year = expense.date.toIso8601String().substring(0, 4);
    grouped[year] = (grouped[year] ?? 0) + expense.amount;
  }
  return grouped;
}

/// 🔔 Shows budget alerts at 75%, 90%, and 100% usage.
void checkBudgetAlerts(double totalSpent, double budget, BuildContext context) {
  if (budget <= 0) return;

  final percentUsed = totalSpent / budget;
  String? message;

  if (percentUsed >= 1) {
    message = "⚠️ You've *exceeded* your budget of \$${budget.toStringAsFixed(2)}.\n\nTotal spent: \$${totalSpent.toStringAsFixed(2)}.";
  } else if (percentUsed >= 0.9) {
    message = "⚠️ You've reached *90%* of your budget.\n\nTotal spent: \$${totalSpent.toStringAsFixed(2)} / \$${budget.toStringAsFixed(2)}.";
  } else if (percentUsed >= 0.75) {
    message = "⚠️ You're at *75%* of your budget.\n\nTotal spent: \$${totalSpent.toStringAsFixed(2)} / \$${budget.toStringAsFixed(2)}.";
  }

  if (message != null) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "Budget Alert",
          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
        ),
        content: Text(
          message!,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.tealAccent),
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Got it"),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

/// 📈 Forecasts next month's spending using linear regression on last N months.
double? forecastNextMonthSpending(Map<String, double> monthlyExpenses, {int monthsToUse = 6}) {
  final sortedMonths = monthlyExpenses.keys.toList()..sort();

  if (sortedMonths.length < 2) return null;

  final recentMonths = sortedMonths.length > monthsToUse
      ? sortedMonths.sublist(sortedMonths.length - monthsToUse)
      : sortedMonths;

  final List<double> x = [];
  final List<double> y = [];

  for (int i = 0; i < recentMonths.length; i++) {
    x.add(i.toDouble());
    y.add(monthlyExpenses[recentMonths[i]] ?? 0);
  }

  final n = x.length;
  final sumX = x.reduce((a, b) => a + b);
  final sumY = y.reduce((a, b) => a + b);
  final sumXY = List.generate(n, (i) => x[i] * y[i]).reduce((a, b) => a + b);
  final sumX2 = x.map((e) => e * e).reduce((a, b) => a + b);

  final denominator = (n * sumX2) - (sumX * sumX);
  if (denominator == 0) return null;

  final m = ((n * sumXY) - (sumX * sumY)) / denominator;
  final b = (sumY - (m * sumX)) / n;

  final predicted = m * n + b;
  return predicted < 0 ? 0 : predicted;
}
