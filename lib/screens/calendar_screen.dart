import 'dart:ui';
import 'package:expenses/models/income.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../db/database_helper.dart';
import '../models/expense.dart';

class CalendarScreen extends StatefulWidget {
  final String username;

  const CalendarScreen({super.key, required this.username});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}



class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<Expense> _expensesForSelectedDay = [];
  List<Income> _incomesForSelectedDay = [];

  // Map<DateTime, bool> to mark days with activity (expenses or incomes)
  Map<DateTime, bool> _activityDays = {};

  final Color primaryColor = const Color(0xFF8E2DE2); // Purple
  final Color accentColor = const Color(0xFF00F0FF); // Neon cyan
  final Color backgroundColor = const Color(0xFF121212); // Dark background

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadActivityForDay(_selectedDay!);
    _loadAllActivityDays();
  }

  Future<void> _loadActivityForDay(DateTime day) async {
    final allExpenses = await DatabaseHelper.instance.getExpenses(widget.username);
    final allIncomes = await DatabaseHelper.instance.getIncome(widget.username);

    final filteredExpenses = allExpenses.where((e) => isSameDay(e.date, day)).toList();
    final filteredIncomes = allIncomes.where((i) => isSameDay(i.date, day)).toList();

    setState(() {
      _expensesForSelectedDay = filteredExpenses;
      _incomesForSelectedDay = filteredIncomes;
    });
  }

  // Load all dates with either expenses or incomes for calendar highlighting
  Future<void> _loadAllActivityDays() async {
    final allExpenses = await DatabaseHelper.instance.getExpenses(widget.username);
    final allIncomes = await DatabaseHelper.instance.getIncome(widget.username);

    final Set<DateTime> days = {};

    for (var e in allExpenses) {
      days.add(DateTime(e.date.year, e.date.month, e.date.day));
    }
    for (var i in allIncomes) {
      days.add(DateTime(i.date.year, i.date.month, i.date.day));
    }

    setState(() {
      _activityDays = { for (var d in days) d : true };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Calendar Activity'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 1.1,
        ),
      ),
      body: Stack(
        children: [
          _backgroundBlur(),
          Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2000, 1, 1),
                lastDay: DateTime.utc(2100, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    _loadActivityForDay(selectedDay);
                  }
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.4),
                        spreadRadius: 2,
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  selectedDecoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  todayTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  defaultTextStyle: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                  ),
                  weekendTextStyle: TextStyle(
                    color: accentColor.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                  ),
                  outsideDaysVisible: false,
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  leftChevronIcon: Icon(Icons.chevron_left, color: accentColor),
                  rightChevronIcon: Icon(Icons.chevron_right, color: accentColor),
                ),

                // Custom marker for days with activity
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, day, events) {
                    if (_activityDays[DateTime(day.year, day.month, day.day)] == true) {
                      return Positioned(
                        bottom: 6,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accentColor,
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withOpacity(0.7),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _expensesForSelectedDay.isEmpty && _incomesForSelectedDay.isEmpty
                    ? Center(
                        child: Text(
                          'No activity for this day.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        children: [
                          // Expenses Section
                          if (_expensesForSelectedDay.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(
                                'Expenses',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                  shadows: [
                                    Shadow(
                                      color: primaryColor.withOpacity(0.5),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ..._expensesForSelectedDay.map((expense) => _buildGlassCard(
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 22,
                                  backgroundColor: accentColor.withOpacity(0.1),
                                  child: Icon(Icons.arrow_upward, color: accentColor),
                                ),
                                title: Text(
                                  expense.category,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontSize: 16,
                                    shadows: [
                                      Shadow(color: primaryColor.withOpacity(0.4), blurRadius: 4),
                                    ],
                                  ),
                                ),
                                subtitle: (expense.notes?.isNotEmpty ?? false)
                                    ? Text(
                                        expense.notes!,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.6),
                                          fontSize: 14,
                                        ),
                                      )
                                    : null,
                                trailing: Text(
                                  '-\$${expense.amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: accentColor,
                                    fontSize: 16,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 8,
                                        color: accentColor.withOpacity(0.7),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )),
                            const SizedBox(height: 16),
                          ],

                          // Incomes Section
                          if (_incomesForSelectedDay.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(
                                'Incomes',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.greenAccent.shade400,
                                  shadows: [
                                    Shadow(
                                      color: Colors.greenAccent.shade700.withOpacity(0.5),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ..._incomesForSelectedDay.map((income) => _buildGlassCard(
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 22,
                                  backgroundColor: Colors.greenAccent.shade400.withOpacity(0.15),
                                  child: Icon(Icons.arrow_downward, color: Colors.greenAccent.shade400),
                                ),
                                title: Text(
                                  income.category,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontSize: 16,
                                    shadows: [
                                      Shadow(color: Colors.greenAccent.shade700.withOpacity(0.4), blurRadius: 4),
                                    ],
                                  ),
                                ),
                                subtitle: (income.notes?.isNotEmpty ?? false)
                                    ? Text(
                                        income.notes!,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.6),
                                          fontSize: 14,
                                        ),
                                      )
                                    : null,
                                trailing: Text(
                                  '+\$${income.amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.greenAccent.shade400,
                                    fontSize: 16,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 8,
                                        color: Colors.greenAccent.shade400.withOpacity(0.7),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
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
