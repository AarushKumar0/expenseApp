import 'dart:ui';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class BudgetScreen extends StatefulWidget {
  final String username;

  const BudgetScreen({super.key, required this.username});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController monthlyBudgetController;
  late final TextEditingController yearlyBudgetController;

  final Color primaryColor = const Color(0xFF8E2DE2); // Purple
  final Color accentColor = const Color(0xFF4A00E0); // Deep violet
  final Color glowColor = const Color(0xFF00F0FF); // Neon glow
  final Color backgroundColor = const Color(0xFF121212); // Dark background

  @override
  void initState() {
    super.initState();
    monthlyBudgetController = TextEditingController();
    yearlyBudgetController = TextEditingController();
    _loadBudget();
  }

  Future<void> _loadBudget() async {
    final budget = await DatabaseHelper.instance.getBudget(widget.username);

    monthlyBudgetController.text = (budget?['monthlyBudget']?.toString() ?? '0');
    yearlyBudgetController.text = (budget?['yearlyBudget']?.toString() ?? '0');
  }

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) return;

    final monthly = double.tryParse(monthlyBudgetController.text) ?? 0;
    final yearly = double.tryParse(yearlyBudgetController.text) ?? 0;

    await DatabaseHelper.instance.insertOrUpdateBudget(
      widget.username,
      monthly,
      yearly,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Budget saved successfully')),
    );
  }

  @override
  void dispose() {
    monthlyBudgetController.dispose();
    yearlyBudgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Set Budget'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 1.2,
        ),
      ),
      body: Stack(
        children: [
          _backgroundBlur(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Text(
                    'Budget',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: glowColor,
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(color: glowColor.withOpacity(0.6), blurRadius: 12),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildGlassCard(
                    child: _buildBudgetField(
                      controller: monthlyBudgetController,
                      label: 'Monthly Budget',
                      errorText: 'Enter monthly budget',
                      icon: Icons.calendar_view_month_rounded,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassCard(
                    child: _buildBudgetField(
                      controller: yearlyBudgetController,
                      label: 'Yearly Budget',
                      errorText: 'Enter yearly budget',
                      icon: Icons.calendar_today_rounded,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save_rounded, color: Colors.white),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 10,
                        shadowColor: glowColor.withOpacity(0.5),
                      ),
                      onPressed: _saveBudget,
                      label: const Text(
                        'Save Budget',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetField({
    required TextEditingController controller,
    required String label,
    required String errorText,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: glowColor),
        labelText: label,
        labelStyle: TextStyle(
          color: glowColor,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: glowColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: (val) {
        if (val == null || val.isEmpty) return errorText;
        final num = double.tryParse(val);
        if (num == null || num < 0) return 'Invalid number';
        return null;
      },
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white.withOpacity(0.05),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  Widget _backgroundBlur() {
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
}
