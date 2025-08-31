import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/recurring_transaction.dart';

class RecurringTransactionsScreen extends StatefulWidget {
  final String username;
  const RecurringTransactionsScreen({super.key, required this.username});

  @override
  State<RecurringTransactionsScreen> createState() => _RecurringTransactionsScreenState();
}

class _RecurringTransactionsScreenState extends State<RecurringTransactionsScreen> {
  List<RecurringTransaction> _recurrings = [];

  @override
  void initState() {
    super.initState();
    _loadRecurrings();
  }

  Future<void> _loadRecurrings() async {
    final list = await DatabaseHelper.instance.getRecurringTransactions(widget.username);
    setState(() {
      _recurrings = list;
    });
  }

  Future<void> _deleteRecurring(int id) async {
    await DatabaseHelper.instance.deleteRecurringTransaction(id);
    _loadRecurrings();
  }

  Future<void> _navigateToEdit([RecurringTransaction? recurring]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditRecurringTransactionScreen(
          username: widget.username,
          recurring: recurring,
        ),
      ),
    );
    _loadRecurrings();
  }

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = const Color(0xFF121212);
    final Color cardColor = const Color(0xFF1E1E28);
    final Color accentStart = const Color(0xFF00B8D4);
    final Color accentEnd = const Color(0xFF00E5FF);
    final Color deleteColor = Colors.redAccent.shade400;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [accentStart, accentEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            'Recurring Transactions',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: 1.1,
              color: Colors.white,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _recurrings.isEmpty
          ? Center(
              child: Text(
                'No recurring transactions.',
                style: TextStyle(fontSize: 18, color: Colors.white54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              itemCount: _recurrings.length,
              itemBuilder: (context, index) {
                final r = _recurrings[index];
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [cardColor.withOpacity(0.9), cardColor.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentEnd.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    title: Text(
                      '${r.category} - \$${r.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      '${r.type == RecurringType.expense ? "Expense" : "Income"}, every ${r.intervalDays} days starting ${r.startDate.toLocal().toIso8601String().substring(0, 10)}',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: accentEnd),
                          onPressed: () => _navigateToEdit(r),
                          tooltip: 'Edit',
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: deleteColor),
                          onPressed: () => _deleteRecurring(r.id!),
                          tooltip: 'Delete',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentEnd,
        child: const Icon(Icons.add, color: Colors.black87),
        tooltip: 'Add Recurring Transaction',
        onPressed: () => _navigateToEdit(),
        elevation: 10,
        splashColor: accentStart.withOpacity(0.7),
      ),
    );
  }
}

class EditRecurringTransactionScreen extends StatefulWidget {
  final String username;
  final RecurringTransaction? recurring;
  const EditRecurringTransactionScreen({super.key, required this.username, this.recurring});

  @override
  State<EditRecurringTransactionScreen> createState() => _EditRecurringTransactionScreenState();
}

class _EditRecurringTransactionScreenState extends State<EditRecurringTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  late String category;
  String? notes;
  late double amount;
  late RecurringType type;
  late DateTime startDate;
  late int intervalDays;

  final categoryController = TextEditingController();
  final notesController = TextEditingController();
  final amountController = TextEditingController();
  final intervalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.recurring != null) {
      category = widget.recurring!.category;
      notes = widget.recurring!.notes;
      amount = widget.recurring!.amount;
      type = widget.recurring!.type;
      startDate = widget.recurring!.startDate;
      intervalDays = widget.recurring!.intervalDays;

      categoryController.text = category;
      notesController.text = notes ?? '';
      amountController.text = amount.toString();
      intervalController.text = intervalDays.toString();
    } else {
      category = '';
      notes = '';
      amount = 0;
      type = RecurringType.expense;
      startDate = DateTime.now();
      intervalDays = 30;
    }
  }

  @override
  void dispose() {
    categoryController.dispose();
    notesController.dispose();
    amountController.dispose();
    intervalController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final rt = RecurringTransaction(
      id: widget.recurring?.id,
      username: widget.username,
      category: categoryController.text.trim(),
      notes: notesController.text.trim(),
      amount: double.parse(amountController.text),
      type: type,
      startDate: startDate,
      intervalDays: int.parse(intervalController.text),
    );

    if (widget.recurring == null) {
      await DatabaseHelper.instance.insertRecurringTransaction(rt);
    } else {
      await DatabaseHelper.instance.updateRecurringTransaction(rt);
    }
    Navigator.pop(context);
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        // Dark mode date picker theme with neon blue accent
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: const Color(0xFF00E5FF),
              onPrimary: Colors.black87,
              surface: const Color(0xFF121212),
              onSurface: Colors.white70,
            ),
            dialogBackgroundColor: const Color(0xFF1E1E28),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF00E5FF),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        startDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = const Color(0xFF121212);
    final Color fieldFillColor = const Color(0xFF1E1E28);
    final Color accentStart = const Color(0xFF00B8D4);
    final Color accentEnd = const Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [accentStart, accentEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            widget.recurring == null
                ? 'Add Recurring Transaction'
                : 'Edit Recurring Transaction',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: 1.2,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _buildInputField(
                controller: categoryController,
                label: 'Category',
                fillColor: fieldFillColor,
                accentStart: accentStart,
                accentEnd: accentEnd,
                validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: notesController,
                label: 'Notes (optional)',
                fillColor: fieldFillColor,
                accentStart: accentStart,
                accentEnd: accentEnd,
                maxLines: null,
                validator: null,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: amountController,
                label: 'Amount',
                fillColor: fieldFillColor,
                accentStart: accentStart,
                accentEnd: accentEnd,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (double.tryParse(val) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<RecurringType>(
                value: type,
                decoration: InputDecoration(
                  labelText: 'Type',
                  labelStyle: TextStyle(color: accentEnd),
                  filled: true,
                  fillColor: fieldFillColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: accentEnd, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                ),
                dropdownColor: fieldFillColor,
                iconEnabledColor: accentEnd,
                style: TextStyle(color: Colors.white, fontSize: 16),
                items: RecurringType.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e == RecurringType.expense ? 'Expense' : 'Income'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => type = val);
                },
              ),
              const SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Start Date: ${startDate.toLocal().toIso8601String().substring(0, 10)}',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                trailing: IconButton(
                  icon: Icon(Icons.calendar_today, color: accentEnd),
                  onPressed: _pickStartDate,
                ),
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: intervalController,
                label: 'Interval (days)',
                fillColor: fieldFillColor,
                accentStart: accentStart,
                accentEnd: accentEnd,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  final v = int.tryParse(val);
                  if (v == null || v <= 0) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 8,
                    shadowColor: accentEnd.withOpacity(0.6),
                    backgroundColor: Colors.transparent,
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accentStart, accentEnd],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: accentEnd.withOpacity(0.4),
                          offset: const Offset(0, 8),
                          blurRadius: 12,
                        )
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          letterSpacing: 1.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required Color fillColor,
    required Color accentStart,
    required Color accentEnd,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int? maxLines = 1,
  }) {
    return Focus(
      child: Builder(builder: (context) {
        final hasFocus = Focus.of(context).hasFocus;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: hasFocus
                ? LinearGradient(
                    colors: [
                      accentStart.withOpacity(0.8),
                      accentEnd.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            boxShadow: hasFocus
                ? [
                    BoxShadow(
                      color: accentEnd.withOpacity(0.5),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.all(2),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            maxLines: maxLines,
            cursorColor: accentEnd,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(
                color: hasFocus ? Colors.white : accentEnd.withOpacity(0.7),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
              filled: true,
              fillColor: fillColor,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        );
      }),
    );
  }
}
