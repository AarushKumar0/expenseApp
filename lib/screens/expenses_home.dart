import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../models/income.dart';
import '../db/database_helper.dart';
import 'add_expense.dart';
import 'calendar_screen.dart';
import 'dashboard.dart';
import 'goals_screen.dart';

class ExpensesScreen extends StatefulWidget {
  final String username;
  const ExpensesScreen({super.key, required this.username});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late Future<List<Expense>> _expensesFuture;
  late Future<List<Income>> _incomesFuture;
  late Future<Map<String, double>?> _budgetFuture;

  final Color _cyanAccent = const Color(0xFF00E5FF);
  final Color _backgroundColor = const Color(0xFF121212);
  final Color _cardColor = Colors.white.withOpacity(0.05);
  final Color _borderColor = Colors.white.withOpacity(0.12);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  void _loadData() {
    _expensesFuture = DatabaseHelper.instance.getExpenses(widget.username);
    _incomesFuture = DatabaseHelper.instance.getIncome(widget.username);
    _budgetFuture = DatabaseHelper.instance.getBudget(widget.username);
  }

  double _calculateTotalAmount(List<dynamic> items) {
    return items.fold(0, (sum, item) => sum + item.amount);
  }


// Helper function to get the start of the week (Sunday)
DateTime startOfWeek(DateTime date) {
  return date.subtract(Duration(days: date.weekday % 7));
}

// Helper function to get the end of the week (Saturday)
DateTime endOfWeek(DateTime date) {
  return startOfWeek(date).add(const Duration(days: 6));
}

String formatWeekRange(DateTime date) {
  final start = startOfWeek(date);
  final end = endOfWeek(date);
  final formatter = DateFormat('MM/dd');
  return '${formatter.format(start)}  - ${formatter.format(end)}';
}

// Updated grouping function snippet
Map<String, List<Expense>> _groupExpensesByRange(List<Expense> expenses, String range) {
  final Map<String, List<Expense>> grouped = {};

  String getGroupKey(DateTime date) {
    switch (range) {
      case 'Day':
        return DateFormat.yMd().format(date);
      case 'Week':
        return formatWeekRange(date);
      case 'Month':
        return DateFormat.yMMM().format(date);
      case 'Year':
        return date.year.toString();
      default:
        return DateFormat.yMd().format(date);
    }
  }

  for (var expense in expenses) {
    final key = getGroupKey(expense.date);
    grouped.putIfAbsent(key, () => []).add(expense);
  }

  return grouped;
}

// Do the same for incomes:

Map<String, List<Income>> _groupIncomesByRange(List<Income> incomes, String range) {
  final Map<String, List<Income>> grouped = {};

  String getGroupKey(DateTime date) {
    switch (range) {
      case 'Day':
        return DateFormat.yMd().format(date);
      case 'Week':
        return formatWeekRange(date);
      case 'Month':
        return DateFormat.yMMM().format(date);
      case 'Year':
        return date.year.toString();
      default:
        return DateFormat.yMd().format(date);
    }
  }

  for (var income in incomes) {
    final key = getGroupKey(income.date);
    grouped.putIfAbsent(key, () => []).add(income);
  }

  return grouped;
}

  Widget _buildBarChartWithIncome(
  Map<String, List<Expense>> groupedExpenses,
  Map<String, List<Income>> groupedIncomes,
) {
  final keys = groupedExpenses.keys.toList();
  keys.sort((a, b) => a.compareTo(b));

  List<BarChartGroupData> barGroups = [];
  int index = 0;
  for (var key in keys) {
    final expensesSum = _calculateTotalAmount(groupedExpenses[key]!);
    final incomesSum = groupedIncomes.containsKey(key)
        ? _calculateTotalAmount(groupedIncomes[key]!)
        : 0;

    barGroups.add(
      BarChartGroupData(
        x: index,
        barsSpace: 6,
        barRods: [
          BarChartRodData(
            toY: expensesSum,
            color: Color(0xFF2978FF), // Neon Electric Blue for expenses
            width: 16,
            borderRadius: BorderRadius.circular(6),
          ),
          BarChartRodData(
            toY: incomesSum.toDouble(),
            color: Color(0xFF00E5FF), // Neon Cyan for income
            width: 16,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
    );
    index++;
  }

  final maxY = [
    ...groupedExpenses.values.expand((e) => e).map((e) => e.amount),
    ...groupedIncomes.values.expand((i) => i).map((i) => i.amount)
  ].fold<double>(0, (prev, amt) => amt > prev ? amt : prev);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Text(
          'Income vs Expenses',
          style: TextStyle(
            color: _cyanAccent,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 3, offset: Offset(1, 1))
            ],
          ),
        ),
      ),
        const SizedBox(height: 8), // Adds vertical space
    
    const SizedBox(height: 8), // space between divider and chart
    
      SizedBox(
        height: 280, // slightly taller for clarity
        child: BarChart(
          BarChartData(
            maxY: maxY * 1.4,
            barGroups: barGroups,
            groupsSpace: 32, // increased spacing between groups
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final label = rodIndex == 0 ? 'Expense' : 'Income';
                  return BarTooltipItem(
                    '$label\n\$${rod.toY.toStringAsFixed(2)}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    int idx = value.toInt();
                    if (idx < 0 || idx >= keys.length) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      child: RotatedBox(
                        quarterTurns: 0, // horizontal labels, no rotation
                        child: Text(
                          keys[idx],
                          style: TextStyle(
                            color: _cyanAccent.withOpacity(0.85),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: maxY / 5 > 0 ? maxY / 5 : 1,
                  reservedSize: 48,
                  getTitlesWidget: (value, _) {
                    if (value == 0) return const SizedBox.shrink();
                    return Text(
                      '\$${value.toInt()}',
                      style: TextStyle(
                        color: _cyanAccent.withOpacity(0.7),
                        fontSize: 13,
                      ),
                    );
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              show: true,
              horizontalInterval: maxY / 5,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: _cyanAccent.withOpacity(0.15), strokeWidth: 1.2),
            ),
            borderData: FlBorderData(show: false),
          ),
        ),
      ),
    ],
  );
}

Widget _buildPieChart(List<Expense> expenses) {
  final Map<String, double> categoryMap = {};
  for (var e in expenses) {
    categoryMap[e.category] = (categoryMap[e.category] ?? 0) + e.amount;
  }

  if (categoryMap.isEmpty) {
    return const Center(
      child: Text('No expense data for pie chart',
          style: TextStyle(color: Colors.white54)),
    );
  }

  final sections = <PieChartSectionData>[];
  final colors = [
    Colors.cyanAccent.shade400,
    Colors.blueAccent.shade400,
    Colors.tealAccent.shade400,
    Colors.lightBlueAccent.shade400,
    Colors.indigoAccent.shade400,
    Colors.deepPurpleAccent.shade400,
    Colors.amberAccent.shade400,
    Colors.pinkAccent.shade400,
  ];

  int colorIndex = 0;
  categoryMap.forEach((category, amount) {
    final color = colors[colorIndex % colors.length];
    colorIndex++;

    sections.add(
      PieChartSectionData(
        color: color,
        value: amount,
        title: '${category}\n\$${amount.toStringAsFixed(0)}',
        titleStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(1, 1))
          ],
        ),
        radius: 70, // bigger radius for clarity
        titlePositionPercentageOffset: 0.55,
        showTitle: true,
      ),
    );
  });

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Text(
          'Expense Breakdown',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: _cyanAccent,
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(1, 1)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8), // spacing between header and divider
      
      const SizedBox(height: 8), // spacing between divider and pie chart
      SizedBox(
        height: 220, // increased height for clarity
        child: PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 50,
            sectionsSpace: 5,
            borderData: FlBorderData(show: false),
          ),
        ),
      ),
    ],
  );
}

Widget _buildIncomePieChart(List<Income> incomes) {
  final Map<String, double> categoryMap = {};
  for (var income in incomes) {
    categoryMap[income.category] = (categoryMap[income.category] ?? 0) + income.amount;
  }

  if (categoryMap.isEmpty) {
    return const Center(
      child: Text(
        'No income data for pie chart',
        style: TextStyle(color: Colors.white54),
      ),
    );
  }

  final sections = <PieChartSectionData>[];
  final colors = [
    Colors.greenAccent.shade400,
    Colors.lightGreenAccent.shade400,
    Colors.limeAccent.shade400,
    Colors.tealAccent.shade400,
    Colors.cyanAccent.shade400,
    Colors.amberAccent.shade400,
    Colors.deepOrangeAccent.shade400,
    Colors.pinkAccent.shade400,
  ];

  int colorIndex = 0;
  categoryMap.forEach((category, amount) {
    final color = colors[colorIndex % colors.length];
    colorIndex++;

    sections.add(
      PieChartSectionData(
        color: color,
        value: amount,
        title: '${category}\n\$${amount.toStringAsFixed(0)}',
        titleStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(1, 1)),
          ],
        ),
        radius: 70,
        titlePositionPercentageOffset: 0.55,
        showTitle: true,
      ),
    );
  });

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Text(
          'Income Breakdown',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.greenAccent.shade400,
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(1, 1)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      const SizedBox(height: 8),
      SizedBox(
        height: 220,
        child: PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 50,
            sectionsSpace: 5,
            borderData: FlBorderData(show: false),
          ),
        ),
      ),
    ],
  );
}


Widget _buildBudgetVsSpendingChart(double budget, double spending, String label) {
  final maxY = (budget > spending ? budget : spending) * 1.3;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            color: _cyanAccent,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(1, 1)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8), // spacing between header and divider
      Divider(
        color: _cyanAccent.withOpacity(0.3),
        thickness: 1,
        indent: 20,
        endIndent: 20,
      ),
      const SizedBox(height: 8), // spacing between divider and chart
      SizedBox(
        height: 180, // increased height slightly
        child: BarChart(
          BarChartData(
            maxY: maxY,
            barGroups: [
              BarChartGroupData(
                x: 0,
                barsSpace: 10,
                barRods: [
                  BarChartRodData(
                    toY: spending,
                    width: 26,
                    borderRadius: BorderRadius.circular(10),
                    color: spending <= budget ? Color(0xFF2978FF) : Color(0xFF2978FF).withOpacity(0.7), // changed from green/red to neon blue variant
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: Colors.white12,
                    ),
                  ),
                  BarChartRodData(
                    toY: budget,
                    width: 26,
                    borderRadius: BorderRadius.circular(10),
                    color: _cyanAccent,
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: Colors.white12,
                    ),
                  ),
                ],
              ),
            ],
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  reservedSize: 36,
                  showTitles: true,
                  getTitlesWidget: (value, meta) => Text(
                    label,
                    style: TextStyle(
                      color: _cyanAccent.withOpacity(0.85),
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  reservedSize: 44,
                  showTitles: true,
                  interval: maxY / 5,
                  getTitlesWidget: (value, meta) => Text(
                    '\$${value.toInt()}',
                    style: TextStyle(
                      color: _cyanAccent.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawHorizontalLine: true,
              horizontalInterval: maxY / 5,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: _cyanAccent.withOpacity(0.15), strokeWidth: 1.2),
            ),
          ),
        ),
      ),
    ],
  );
}



  /// Glassmorphic styled card container for all content blocks
  Widget _glassCard({
    required Widget child,
    double? height,
    EdgeInsets? padding,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: _cardColor,
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: _cyanAccent.withOpacity(0.15),
            blurRadius: 24,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
        gradient: LinearGradient(
          colors: [
            _cyanAccent.withOpacity(0.12),
            Colors.blueAccent.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: height,
            padding: padding ?? const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );
  }

  /// Builds the grouped expense list with collapsible tiles
  /// Builds the grouped income & expense list with collapsible tiles
Widget _buildGroupedExpenseList(
  Map<String, List<Expense>> groupedExpenses,
  Map<String, List<Income>> groupedIncomes,
) {
  // Combine all keys from both maps
  final allKeys = <String>{
    ...groupedExpenses.keys,
    ...groupedIncomes.keys,
  }.toList();

  allKeys.sort((a, b) => a.compareTo(b));

  return ListView.builder(
    physics: const NeverScrollableScrollPhysics(),
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    itemCount: allKeys.length,
    itemBuilder: (context, idx) {
      final key = allKeys[idx];
      final expenses = groupedExpenses[key] ?? [];
      final incomes = groupedIncomes[key] ?? [];

      final totalExpenses = _calculateTotalAmount(expenses);
      final totalIncomes = _calculateTotalAmount(incomes);

      return ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        collapsedTextColor: _cyanAccent,
        textColor: _cyanAccent,
        iconColor: _cyanAccent,
        collapsedIconColor: _cyanAccent,
        title: Text(
          key,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            shadows: [
              Shadow(
                color: Colors.black87,
                offset: Offset(1, 1),
                blurRadius: 3,
              ),
            ],
          ),
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                'Expenses: \$${totalExpenses.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: _cyanAccent.withOpacity(0.85),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Income: \$${totalIncomes.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.greenAccent.shade400,
                ),
              ),
            ),
          ],
        ),
        children: [
          if (expenses.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
              child: Text(
                'Expenses',
                style: TextStyle(
                  color: _cyanAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            ...expenses.map(
              (e) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  dense: true,
                  title: Text(
                    e.category,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: Text(
                    '-\$${e.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: _cyanAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    DateFormat.yMMMd().format(e.date),
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (incomes.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
              child: Text(
                'Income',
                style: TextStyle(
                  color: Colors.greenAccent.shade400,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            ...incomes.map(
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  dense: true,
                  title: Text(
                    i.category,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: Text(
                    '+\$${i.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.greenAccent.shade400,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    DateFormat.yMMMd().format(i.date),
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}

Widget _buildBudgetVsSpendingTabs({
  required double expenseAmount,
  required double expenseBudget,
 
}) {
  double expensePercent =
      expenseBudget > 0 ? (expenseAmount / expenseBudget).clamp(0, 1) : 0;
 

  final textStyleLabel = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 18,
    color: _cyanAccent,
  );

  final textStyleAmount = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 22,
    color: Colors.white,
  );

  final textStylePercent = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 14,
    color: _cyanAccent.withOpacity(0.8),
  );

  return Container(
  margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(28),
    color: _cardColor,
    border: Border.all(color: _borderColor),
    boxShadow: [
      BoxShadow(
        color: _cyanAccent.withOpacity(0.15),
        blurRadius: 24,
        spreadRadius: 2,
        offset: const Offset(0, 8),
      ),
    ],
    gradient: LinearGradient(
      colors: [
        _cyanAccent.withOpacity(0.12),
        Colors.blueAccent.withOpacity(0.06),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      // Expenses Tab
      Flexible(  // <-- Wrap Column with Flexible so Row constraints child width
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, // better alignment
          children: [
            Text('Expenses', style: textStyleLabel),
            const SizedBox(height: 8),
            Text('\$${expenseAmount.toStringAsFixed(2)}', style: textStyleAmount),
            Text('Budget', style: textStyleLabel),
            const SizedBox(height: 8),
            Text('\$${expenseBudget.toStringAsFixed(2)}', style: textStyleAmount),
            const SizedBox(height: 6),
            Text(
              expenseBudget > 0
                  ? '${(expensePercent * 100).toStringAsFixed(1)}% of budget used'
                  : 'No budget set',
              style: textStylePercent,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 8,
              width: double.infinity, // inside Flexible, this works fine
              child: LinearProgressIndicator(
                value: expensePercent,
                backgroundColor: Colors.white12,
                color: expensePercent > 1 ? Colors.redAccent : _cyanAccent,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

}

/// Builds the tab content for daily/weekly/monthly/yearly views
Widget _buildTabContent(
  List<Expense> expenses,
  List<Income> incomes,
  String range, {
  double? monthlyBudget,
  double? yearlyBudget,
}) {
  final groupedExpenses = _groupExpensesByRange(expenses, range);
  final groupedIncomes = _groupIncomesByRange(incomes, range);

  Widget budgetChart = const SizedBox.shrink();
  Widget budgetTab = const SizedBox.shrink();

  if (range == 'Month' && monthlyBudget != null) {
    final currentMonthSpending = expenses
        .where((e) => e.date.month == DateTime.now().month)
        .fold(0.0, (sum, e) => sum + e.amount);
    budgetChart = _buildBudgetVsSpendingChart(
        monthlyBudget, currentMonthSpending, 'Monthly Budget vs Spending');
    budgetTab = _buildBudgetVsSpendingTabs(expenseAmount: currentMonthSpending, expenseBudget: monthlyBudget);
  } else if (range == 'Year' && yearlyBudget != null) {
    final currentYearSpending = expenses
        .where((e) => e.date.year == DateTime.now().year)
        .fold(0.0, (sum, e) => sum + e.amount);
    budgetChart = _buildBudgetVsSpendingChart(
        yearlyBudget, currentYearSpending, 'Yearly Budget vs Spending');
    budgetTab = _buildBudgetVsSpendingTabs(expenseAmount: currentYearSpending, expenseBudget: yearlyBudget);
  }

  return SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bar chart comparing income vs expenses over the selected range
        _glassCard(
          height: 400,
          child: _buildBarChartWithIncome(groupedExpenses, groupedIncomes),
        ),

        if (budgetChart is! SizedBox) ...[
          _glassCard(height: 400, child: budgetChart),
          _glassCard(height: 300, child: budgetTab)
        ],

        // Expense breakdown pie chart
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Expense Breakdown',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: _cyanAccent,
                  shadows: const [
                    Shadow(
                      color: Colors.black87,
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(height: 300, child: _buildPieChart(expenses)),
            ],
          ),
        ),

        // Income breakdown pie chart
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Income Breakdown',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.greenAccent.shade400,
                  shadows: const [
                    Shadow(
                      color: Colors.black87,
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(height: 300, child: _buildIncomePieChart(incomes)),
            ],
          ),
        ),

        // List of grouped expenses with expandable tiles
        _glassCard(
          child: _buildGroupedExpenseList(groupedExpenses, groupedIncomes),
        ),
        const SizedBox(height: 40),
      ],
    ),
  );
}

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: _backgroundColor,
    extendBodyBehindAppBar: false,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: Text(
        'Expenses',
        style: TextStyle(
          color: _cyanAccent,
          fontWeight: FontWeight.bold,
          fontSize: 28,
          letterSpacing: 1.3,
          shadows: const [
            Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 3),
          ],
        ),
      ),
      bottom: TabBar(
        controller: _tabController,
        labelColor: _cyanAccent,
        unselectedLabelColor: Colors.white70,
        indicatorColor: _cyanAccent,
        indicatorWeight: 4,
        tabs: const [
          Tab(text: 'Daily'),
          Tab(text: 'Weekly'),
          Tab(text: 'Monthly'),
          Tab(text: 'Yearly'),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.dashboard),
          color: _cyanAccent,
          tooltip: 'Dashboard',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DashboardScreen(username: widget.username),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.calendar_today),
          color: _cyanAccent,
          tooltip: 'Calendar',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CalendarScreen(username: widget.username),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.flag),
          color: _cyanAccent,
          tooltip: 'Goals',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GoalsScreen(username: widget.username),
            ),
          ),
        ),
      ],
    ),
    body: FutureBuilder<List<Expense>>(
      future: _expensesFuture,
      builder: (context, expenseSnapshot) {
        if (expenseSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.cyanAccent),
          );
        } else if (expenseSnapshot.hasError) {
          return const Center(
            child: Text('Error loading expenses',
                style: TextStyle(color: Colors.redAccent)),
          );
        } else if (!expenseSnapshot.hasData || expenseSnapshot.data!.isEmpty) {
          return const Center(
            child: Text('No expenses found.',
                style: TextStyle(color: Colors.white70)),
          );
        }

        final expenses = expenseSnapshot.data!;

        return FutureBuilder<List<Income>>(
          future: _incomesFuture,
          builder: (context, incomeSnapshot) {
            if (incomeSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.cyanAccent),
              );
            } else if (incomeSnapshot.hasError) {
              return const Center(
                child: Text('Error loading income',
                    style: TextStyle(color: Colors.redAccent)),
              );
            } else if (!incomeSnapshot.hasData) {
              return const Center(
                child: Text('No income data found.',
                    style: TextStyle(color: Colors.white70)),
              );
            }

            final incomes = incomeSnapshot.data!;

            return FutureBuilder<Map<String, double>?>(
              future: _budgetFuture,
              builder: (context, budgetSnapshot) {
                if (budgetSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.cyanAccent),
                  );
                } else if (budgetSnapshot.hasError) {
                  return const Center(
                    child: Text('Error loading budgets',
                        style: TextStyle(color: Colors.redAccent)),
                  );
                }

                final budgetData = budgetSnapshot.data;
                final monthlyBudget = budgetData?['monthlyBudget'];
                final yearlyBudget = budgetData?['yearlyBudget'];

                // Wrap TabBarView in Column + Expanded for proper height
                return Column(
                  children: [
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildTabContent(expenses, incomes, 'Day'),
                          _buildTabContent(expenses, incomes, 'Week'),
                          _buildTabContent(expenses, incomes, 'Month',
                              monthlyBudget: monthlyBudget),
                          _buildTabContent(expenses, incomes, 'Year',
                              yearlyBudget: yearlyBudget),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    ),
    floatingActionButton: FloatingActionButton(
      backgroundColor: _cyanAccent,
      elevation: 8,
      splashColor: Colors.blueAccent,
      tooltip: 'Add Expense',
      child: const Icon(Icons.add, color: Colors.black, size: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddExpenseScreen(username: widget.username),
          ),
        );
        setState(() => _loadData());
      },
    ),
  );
}
    }