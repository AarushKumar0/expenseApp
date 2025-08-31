import 'dart:ui';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/categories.dart';

class CategoryManagementScreen extends StatefulWidget {
  final String username;
  final String categoryType; // 'expense' or 'income'

  const CategoryManagementScreen({
    super.key,
    required this.username,
    required this.categoryType,
  });

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  List<Category> _categories = [];
  final TextEditingController _newCategoryController = TextEditingController();

  final Color primaryColor = const Color(0xFF8E2DE2);
  final Color accentColor = const Color(0xFF00F0FF);
  final Color backgroundColor = const Color(0xFF121212);

  static const List<String> _defaultExpenseCategories = [
    "Rent / Mortgage", "Utilities", "Food & Groceries", "Coffee / Dining Out",
    "Shopping / Clothing", "Entertainment", "Subscriptions", "Transportation",
    "Health & Medical", "Education", "Household Supplies", "Pets", "Work-related",
    "Credit Card Payments / Loans", "Gifts & Donations", "Personal Care",
    "Travel & Vacation", "Mobile / Phone Bills", "Repairs & Maintenance",
    "Savings / Investments", "Miscellaneous", "Cash / ATM Withdrawals"
  ];

  static const List<String> _defaultIncomeCategories = [
    "Salary", "Bonus", "Interest", "Dividends", "Rental Income",
    "Freelance", "Gifts", "Sale of Assets", "Other Income"
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await DatabaseHelper.instance.getCategories(widget.username, type: widget.categoryType);
    if (cats.isEmpty) {
      final defaultList = widget.categoryType == 'income' ? _defaultIncomeCategories : _defaultExpenseCategories;
      for (final name in defaultList) {
        await DatabaseHelper.instance.insertCategory(
          Category(username: widget.username, name: name, type: widget.categoryType),
        );
      }
      return _loadCategories();
    }
    setState(() => _categories = cats);
  }

  Future<void> _addCategory() async {
    final newName = _newCategoryController.text.trim();
    if (newName.isEmpty) return;

    final exists = _categories.any((cat) => cat.name.toLowerCase() == newName.toLowerCase());
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Category already exists."),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await DatabaseHelper.instance.insertCategory(
      Category(username: widget.username, name: newName, type: widget.categoryType),
    );
    _newCategoryController.clear();
    _loadCategories();
  }

  Future<void> _deleteCategory(int id) async {
    await DatabaseHelper.instance.deleteCategory(id);
    _loadCategories();
  }

  @override
  void dispose() {
    _newCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.categoryType == 'income' ? "Manage Income Categories" : "Manage Expense Categories";

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 22,
          color: Colors.white,
          letterSpacing: 1.1,
        ),
      ),
      body: Stack(
        children: [
          _backgroundBlur(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _newCategoryController,
                  decoration: InputDecoration(
                    labelText: "New Category",
                    labelStyle: TextStyle(color: accentColor.withOpacity(0.8)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: accentColor.withOpacity(0.4)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: accentColor, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.add, color: accentColor),
                      tooltip: "Add Category",
                      onPressed: _addCategory,
                    ),
                  ),
                  style: TextStyle(color: Colors.white),
                  onSubmitted: (_) => _addCategory(),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: _categories.isEmpty
                      ? Center(
                          child: Text(
                            'No categories found.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => Divider(color: Colors.white.withOpacity(0.1)),
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            return _buildGlassCard(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                title: Text(
                                  cat.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete_outline, color: Colors.redAccent.shade100),
                                  tooltip: 'Delete Category',
                                  onPressed: () => _deleteCategory(cat.id!),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white.withOpacity(0.05),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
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
