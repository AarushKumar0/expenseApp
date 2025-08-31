import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // for nice date formatting
import '../db/database_helper.dart';
import '../models/goal.dart';

class GoalsScreen extends StatefulWidget {
  final String username;
  const GoalsScreen({super.key, required this.username});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  List<Goal> _goals = [];

  // Dark mode colors & vibrant accents
  final Color primaryColor = const Color(0xFF90CAF9);       // light blue
  final Color accentColor = const Color(0xFF00E5FF);        // bright cyan
  final Color backgroundColor = const Color(0xFF121212);    // dark background
  final Color cardColor = Colors.white.withOpacity(0.05);  // translucent dark card
  final Color borderColor = Colors.white.withOpacity(0.12); // subtle border

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final list = await DatabaseHelper.instance.getGoals(widget.username);
    setState(() => _goals = list);
  }

  Future<void> _deleteGoal(int id) async {
    await DatabaseHelper.instance.deleteGoal(id);
    _loadGoals();
  }

  Future<void> _navigateToEdit([Goal? goal]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditGoalScreen(username: widget.username, goal: goal),
      ),
    );
    _loadGoals();
  }

   @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Savings Goals'),
        backgroundColor: Colors.black,
        elevation: 8,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 24,
          letterSpacing: 1.3,
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _goals.isEmpty
          ? Center(
              child: Text(
                'No goals set.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
              itemCount: _goals.length,
              separatorBuilder: (_, __) => const SizedBox(height: 20),
              itemBuilder: (context, index) {
                final goal = _goals[index];
                final percentComplete =
                    (goal.currentAmount / goal.targetAmount * 100).clamp(0, 100);

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: cardColor,
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.15),
                        blurRadius: 18,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    gradient: LinearGradient(
                      colors: [
                        Colors.cyan.withOpacity(0.12),
                        Colors.blueAccent.withOpacity(0.08),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                    title: Text(
                      goal.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: primaryColor,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.6),
                            offset: const Offset(1, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Target: \$${goal.targetAmount.toStringAsFixed(2)} by ${DateFormat.yMMMd().format(goal.targetDate)}',
                        style: TextStyle(
                          color: primaryColor.withOpacity(0.7),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    trailing: SizedBox(
                      width: 75,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${percentComplete.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: percentComplete >= 100
                                  ? Colors.greenAccent.shade400
                                  : accentColor,
                              fontSize: 18,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  offset: const Offset(1, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => _deleteGoal(goal.id!),
                            splashColor: accentColor.withOpacity(0.3),
                            child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Icon(
                                Icons.delete_outline,
                                color: accentColor,
                                size: 26,
                                semanticLabel: 'Delete Goal',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    onTap: () => _navigateToEdit(goal),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentColor,
        child: const Icon(Icons.add, size: 32, color: Colors.black),
        tooltip: 'Add Goal',
        onPressed: () => _navigateToEdit(),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

}

class EditGoalScreen extends StatefulWidget {
  final String username;
  final Goal? goal;

  const EditGoalScreen({super.key, required this.username, this.goal});

  @override
  State<EditGoalScreen> createState() => _EditGoalScreenState();
}

class _EditGoalScreenState extends State<EditGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final targetAmountController = TextEditingController();
  final currentAmountController = TextEditingController();
  DateTime targetDate = DateTime.now().add(const Duration(days: 30));

  final Color primaryColor = const Color(0xFF90CAF9);
  final Color accentColor = const Color(0xFF00E5FF);
  final Color backgroundColor = const Color(0xFF121212);

  @override
  void initState() {
    super.initState();
    if (widget.goal != null) {
      nameController.text = widget.goal!.name;
      targetAmountController.text = widget.goal!.targetAmount.toString();
      currentAmountController.text = widget.goal!.currentAmount.toString();
      targetDate = widget.goal!.targetDate;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    targetAmountController.dispose();
    currentAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: accentColor,
              onPrimary: Colors.black,
              onSurface: primaryColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: accentColor),
            ),
            dialogBackgroundColor: backgroundColor,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => targetDate = picked);
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) return;

    final goal = Goal(
      id: widget.goal?.id,
      username: widget.username,
      name: nameController.text.trim(),
      targetAmount: double.parse(targetAmountController.text),
      currentAmount: double.parse(currentAmountController.text),
      targetDate: targetDate,
    );

    if (widget.goal == null) {
      await DatabaseHelper.instance.insertGoal(goal);
    } else {
      await DatabaseHelper.instance.updateGoal(goal);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(widget.goal == null ? 'Add Goal' : 'Edit Goal'),
        backgroundColor: accentColor,
        elevation: 8,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 22,
          letterSpacing: 1.1,
          color: Colors.black,
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _buildTextField(
                controller: nameController,
                label: 'Goal Name',
                primaryColor: primaryColor,
                accentColor: accentColor,
                theme: theme,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: targetAmountController,
                label: 'Target Amount',
                primaryColor: primaryColor,
                accentColor: accentColor,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                theme: theme,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (double.tryParse(val) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: currentAmountController,
                label: 'Current Amount Saved',
                primaryColor: primaryColor,
                accentColor: accentColor,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                theme: theme,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (double.tryParse(val) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 28),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Target Date',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600, color: primaryColor),
                ),
                subtitle: Text(
                  DateFormat.yMMMMd().format(targetDate),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: primaryColor.withOpacity(0.8)),
                ),
                trailing: IconButton(
                  icon: Icon(Icons.calendar_today, color: accentColor),
                  tooltip: 'Pick Target Date',
                  onPressed: _pickTargetDate,
                  splashRadius: 24,
                ),
              ),
              const SizedBox(height: 36),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                    elevation: 8,
                    shadowColor: accentColor.withOpacity(0.6),
                  ),
                  onPressed: _saveGoal,
                  child: const Text('Save Goal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required Color primaryColor,
    required Color accentColor,
    required ThemeData theme,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodyLarge
            ?.copyWith(color: primaryColor.withOpacity(0.9)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
      ),
      style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
    );
  }
}
