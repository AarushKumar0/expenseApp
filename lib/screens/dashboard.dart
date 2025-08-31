import 'dart:ui';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/expense.dart';
import '../models/income.dart';
import 'add_expense.dart';
import 'add_income.dart';
import 'budget_edit_screen.dart';
import 'expenses_home.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  const DashboardScreen({super.key, required this.username});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Expense> _expenses = [];
  List<Income> _income = [];
  double _monthlyBudget = 0;
  double _yearlyBudget = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }

  Future<void> _loadFinancialData() async {
    setState(() => _loading = true);
    final expenses = await DatabaseHelper.instance.getExpenses(widget.username);
    final income = await DatabaseHelper.instance.getIncome(widget.username);
    final budgetMap = await DatabaseHelper.instance.getBudget(widget.username);

    setState(() {
      _expenses = expenses;
      _income = income;
      _monthlyBudget = budgetMap?['monthlyBudget'] ?? 0;
      _yearlyBudget = budgetMap?['yearlyBudget'] ?? 0;
      _loading = false;
    });
  }

  double get totalIncome => _income.fold(0, (sum, item) => sum + item.amount);
  double get totalExpenses => _expenses.fold(0, (sum, item) => sum + item.amount);

  @override
  Widget build(BuildContext context) {
    final balance = totalIncome - totalExpenses;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadFinancialData,
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildBackground(),
          _loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white70))
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildCard(
                          title: 'Total Income',
                          value: "\$${totalIncome.toStringAsFixed(2)}",
                          icon: Icons.arrow_downward,
                          iconColor: Colors.greenAccent,
                        ),
                        const SizedBox(height: 16),
                        _buildCard(
                          title: 'Total Expenses',
                          value: "\$${totalExpenses.toStringAsFixed(2)}",
                          icon: Icons.arrow_upward,
                          iconColor: Colors.redAccent,
                        ),
                        const SizedBox(height: 16),
                        _buildCard(
                          title: 'Balance',
                          value: "\$${balance.toStringAsFixed(2)}",
                          icon: Icons.account_balance_wallet_outlined,
                          iconColor: balance >= 0 ? Colors.green : Colors.red,
                        ),
                        const SizedBox(height: 16),
                        _buildCard(
                          title: 'Monthly Budget',
                          value: "\$${_monthlyBudget.toStringAsFixed(2)}",
                          icon: Icons.calendar_view_month,
                          iconColor: Colors.amberAccent,
                        ),
                        const SizedBox(height: 16),
                        _buildCard(
                          title: 'Yearly Budget',
                          value: "\$${_yearlyBudget.toStringAsFixed(2)}",
                          icon: Icons.calendar_today_outlined,
                          iconColor: Colors.deepOrangeAccent,
                        ),
                        const SizedBox(height: 32),
                        _buildNavigationButton('View Expenses', Icons.list_alt_outlined, () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExpensesScreen(username: widget.username),
                            ),
                          );
                          _loadFinancialData();
                        }),
                        const SizedBox(height: 12),
                        _buildNavigationButton('Add Expense', Icons.add_circle_outline, () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddExpenseScreen(username: widget.username),
                            ),
                          );
                          _loadFinancialData();
                        }),
                        const SizedBox(height: 12),
                        _buildNavigationButton('Add Income', Icons.add_circle, () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddIncomeScreen(username: widget.username),
                            ),
                          );
                          _loadFinancialData();
                        }),
                        const SizedBox(height: 12),
                        _buildNavigationButton('Edit Budget', Icons.edit, () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BudgetScreen(username: widget.username),
                            ),
                          );
                          _loadFinancialData();
                        }),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0f0c29), Color(0xFF302b63), Color(0xFF24243e)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        color: Colors.white.withOpacity(0.08),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(4, 8),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: iconColor.withOpacity(0.18),
                  radius: 28,
                  child: Icon(icon, size: 28, color: iconColor),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          )),
                      const SizedBox(height: 6),
                      Text(value,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white.withOpacity(0.9), size: 22),
      label: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        backgroundColor: Colors.white.withOpacity(0.1),
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        shadowColor: Colors.black87,
      ),
      onPressed: onPressed,
    );
  }
}
