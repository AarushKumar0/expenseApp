import 'dart:ui';
import 'package:expenses/screens/categorie_management_screen.dart';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/income.dart';
import '../models/categories.dart';
import '../models/recurring_transaction.dart';

class AddIncomeScreen extends StatefulWidget {
  final String username;
  const AddIncomeScreen({super.key, required this.username});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  List<Category> categories = [];
  String? categoryName;
  String description = '';
  double amount = 0;
  DateTime selectedDate = DateTime.now();

  bool isRecurring = false;
  int intervalDays = 30;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await DatabaseHelper.instance.getCategories(widget.username, type: 'income');
    setState(() {
      categories = cats;
      if (cats.isNotEmpty) categoryName = cats.first.name;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _saveIncome() async {
    if (!_formKey.currentState!.validate() || categoryName == null) return;

    final income = Income(
      username: widget.username,
      category: categoryName!,
      notes: description,
      amount: amount,
      date: selectedDate,
    );

    await DatabaseHelper.instance.insertIncome(income);

    if (isRecurring) {
      final recurring = RecurringTransaction(
        username: widget.username,
        category: categoryName!,
        notes: description,
        amount: amount,
        type: RecurringType.income,
        startDate: selectedDate,
        intervalDays: intervalDays,
      );
      await DatabaseHelper.instance.insertRecurringTransaction(recurring);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Add Income", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade800,
        elevation: 12,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Colors.white),
            tooltip: 'Manage Categories',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryManagementScreen(
                    username: widget.username,
                    categoryType: 'income',
                  ),
                ),
              );
              _loadCategories();
            },
          ),
        ],
      ),
      body: categories.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildCard(
                      child: DropdownButtonFormField<String>(
                        dropdownColor: const Color(0xFF1F1B24),
                        style: const TextStyle(color: Colors.white),
                        value: categoryName,
                        items: categories
                            .map((e) => DropdownMenuItem(
                                  value: e.name,
                                  child: Text(e.name),
                                ))
                            .toList(),
                        onChanged: (val) => setState(() => categoryName = val),
                        decoration: _inputDecoration('Category', Icons.category_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildCard(
                      child: TextFormField(
                        decoration: _inputDecoration('Description', Icons.notes_outlined),
                        style: const TextStyle(color: Colors.white),
                        onChanged: (val) => description = val,
                        validator: (val) =>
                            val == null || val.isEmpty ? 'Please enter a description' : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildCard(
                      child: TextFormField(
                        decoration: _inputDecoration('Amount', Icons.attach_money_rounded),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: Colors.white),
                        onChanged: (val) => amount = double.tryParse(val) ?? 0,
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Please enter amount';
                          final parsed = double.tryParse(val);
                          if (parsed == null || parsed <= 0) return 'Enter valid amount > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Date',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: Colors.white)),
                        subtitle: Text(
                          "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepPurpleAccent.withOpacity(0.6),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Icon(Icons.calendar_today_rounded,
                              color: Colors.deepPurpleAccent.shade700),
                        ),
                        onTap: () => _selectDate(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildCard(
                      child: SwitchListTile(
                        title: const Text('Make Recurring',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                        secondary: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepPurpleAccent.withOpacity(0.6),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.autorenew_rounded, color: Colors.deepPurpleAccent),
                        ),
                        activeColor: Colors.deepPurpleAccent,
                        value: isRecurring,
                        onChanged: (val) => setState(() => isRecurring = val),
                      ),
                    ),
                    if (isRecurring) ...[
                      const SizedBox(height: 16),
                      _buildCard(
                        child: TextFormField(
                          decoration: _inputDecoration('Interval (days)', Icons.timelapse_rounded),
                          initialValue: intervalDays.toString(),
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          onChanged: (val) {
                            final parsed = int.tryParse(val);
                            if (parsed != null && parsed > 0) intervalDays = parsed;
                          },
                          validator: (val) {
                            if (!isRecurring) return null;
                            final v = int.tryParse(val ?? '');
                            if (v == null || v <= 0) return 'Invalid interval';
                            return null;
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                        style: ElevatedButton.styleFrom(
                          elevation: 20,
                          backgroundColor: Colors.deepPurpleAccent.shade700,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          shadowColor: Colors.deepPurpleAccent.withOpacity(0.6),
                        ),
                        onPressed: _saveIncome,
                        label: const Text(
                          'Save Income',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Container(
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurpleAccent.withOpacity(0.6),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.deepPurpleAccent),
      ),
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: const Color(0xFF1F1B24),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: child,
          ),
        ),
      ),
    );
  }
}
