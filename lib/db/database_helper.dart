import 'package:expenses/models/categories.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/account.dart';
import '../models/expense.dart';
import '../models/income.dart';  // New income model import
import '../models/recurring_transaction.dart';
import '../models/goal.dart';
import '../models/budget.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expense_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 9,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts (
        username TEXT PRIMARY KEY,
        password TEXT NOT NULL,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        category TEXT NOT NULL,
        notes TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (username) REFERENCES accounts(username)
      )
    ''');

    await db.execute('''
      CREATE TABLE income (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        category TEXT NOT NULL,
        notes TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (username) REFERENCES accounts(username)
      )
    ''');

    await db.execute('''
      CREATE TABLE budget (
        username TEXT PRIMARY KEY,
        monthly_budget REAL DEFAULT 0,
        yearly_budget REAL DEFAULT 0,
        FOREIGN KEY (username) REFERENCES accounts(username)
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        category TEXT NOT NULL,
        notes TEXT,
        amount REAL NOT NULL,
        type INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        interval_days INTEGER NOT NULL,
        FOREIGN KEY (username) REFERENCES accounts(username)
      )
    ''');

    await db.execute('''
      CREATE TABLE goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        name TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL DEFAULT 0,
        target_date TEXT NOT NULL,
        FOREIGN KEY (username) REFERENCES accounts(username)
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        UNIQUE(username, name, type),
        FOREIGN KEY (username) REFERENCES accounts(username)
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE recurring_transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT NOT NULL,
          category TEXT NOT NULL,
          notes TEXT,
          amount REAL NOT NULL,
          type INTEGER NOT NULL,
          start_date TEXT NOT NULL,
          interval_days INTEGER NOT NULL,
          FOREIGN KEY (username) REFERENCES accounts(username)
        )
      ''');

      await db.execute('''
        CREATE TABLE goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT NOT NULL,
          name TEXT NOT NULL,
          target_amount REAL NOT NULL,
          current_amount REAL NOT NULL DEFAULT 0,
          target_date TEXT NOT NULL,
          FOREIGN KEY (username) REFERENCES accounts(username)
        )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT NOT NULL,
          name TEXT NOT NULL,
          UNIQUE(username, name),
          FOREIGN KEY (username) REFERENCES accounts(username)
        )
      ''');

      await db.execute('''
        CREATE TABLE income (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT NOT NULL,
          category TEXT NOT NULL,
          notes TEXT,
          amount REAL NOT NULL,
          date TEXT NOT NULL,
          FOREIGN KEY (username) REFERENCES accounts(username)
        )
      ''');
    }

    if (oldVersion < 9) {
      await db.execute('ALTER TABLE categories ADD COLUMN type TEXT NOT NULL DEFAULT "expense"');
    }
  }

  // Account methods
  Future<int> insertAccount(Account account) async {
    final db = await instance.database;
    return await db.insert('accounts', account.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<Account> getAccount(String username) async {
    final db = await instance.database;
    final maps = await db.query('accounts', where: 'username = ?', whereArgs: [username]);
    if (maps.isNotEmpty) {
      return Account.fromMap(maps.first);
    } else {
      throw Exception('User not found');
    }
  }

  Future<bool> checkUsernameExists(String username) async {
    final db = await instance.database;
    final maps = await db.query('accounts', where: 'username = ?', whereArgs: [username]);
    return maps.isNotEmpty;
  }

  // Expense methods
  Future<List<Expense>> getExpenses(String username) async {
    final db = await instance.database;
    final maps = await db.query('expenses', where: 'username = ?', whereArgs: [username], orderBy: 'date DESC');
    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await instance.database;
    return await db.insert('expenses', expense.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await instance.database;
    return await db.update('expenses', expense.toMap(), where: 'id = ?', whereArgs: [expense.id]);
  }

  Future<int> deleteExpense(int id) async {
    final db = await instance.database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // Income methods
  Future<List<Income>> getIncome(String username) async {
    final db = await instance.database;
    final maps = await db.query('income', where: 'username = ?', whereArgs: [username], orderBy: 'date DESC');
    return maps.map((map) => Income.fromMap(map)).toList();
  }

  Future<int> insertIncome(Income income) async {
    final db = await instance.database;
    return await db.insert('income', income.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateIncome(Income income) async {
    final db = await instance.database;
    return await db.update('income', income.toMap(), where: 'id = ?', whereArgs: [income.id]);
  }

  Future<int> deleteIncome(int id) async {
    final db = await instance.database;
    return await db.delete('income', where: 'id = ?', whereArgs: [id]);
  }

  // Budget methods
  Future<Map<String, double>?> getBudget(String username) async {
    final db = await instance.database;
    final maps = await db.query('budget', where: 'username = ?', whereArgs: [username]);
    if (maps.isNotEmpty) {
      return {
        'monthlyBudget': maps.first['monthly_budget'] as double,
        'yearlyBudget': maps.first['yearly_budget'] as double,
      };
    }
    return null;
  }

  Future<int> insertOrUpdateBudget(String username, double monthlyBudget, double yearlyBudget) async {
    final db = await instance.database;
    return await db.insert('budget', {
      'username': username,
      'monthly_budget': monthlyBudget,
      'yearly_budget': yearlyBudget,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Recurring Transactions
  Future<List<RecurringTransaction>> getRecurringTransactions(String username) async {
    final db = await instance.database;
    final maps = await db.query('recurring_transactions', where: 'username = ?', whereArgs: [username]);
    return maps.map((map) => RecurringTransaction.fromMap(map)).toList();
  }

  Future<int> insertRecurringTransaction(RecurringTransaction rt) async {
    final db = await instance.database;
    return await db.insert('recurring_transactions', rt.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateRecurringTransaction(RecurringTransaction rt) async {
    final db = await instance.database;
    return await db.update('recurring_transactions', rt.toMap(), where: 'id = ?', whereArgs: [rt.id]);
  }

  Future<int> deleteRecurringTransaction(int id) async {
    final db = await instance.database;
    return await db.delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }

  // Goals
  Future<List<Goal>> getGoals(String username) async {
    final db = await instance.database;
    final maps = await db.query('goals', where: 'username = ?', whereArgs: [username]);
    return maps.map((map) => Goal.fromMap(map)).toList();
  }

  Future<int> insertGoal(Goal goal) async {
    final db = await instance.database;
    return await db.insert('goals', goal.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateGoal(Goal goal) async {
    final db = await instance.database;
    return await db.update('goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<int> deleteGoal(int id) async {
    final db = await instance.database;
    return await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }

  // Categories
  Future<List<Category>> getCategories(String username, {String? type}) async {
    final db = await instance.database;
    String whereClause;
    List<dynamic> whereArgs;
    if (type != null) {
      whereClause = 'username = ? AND type = ?';
      whereArgs = [username, type];
    } else {
      whereClause = 'username = ?';
      whereArgs = [username];
    }
    final maps = await db.query('categories', where: whereClause, whereArgs: whereArgs, orderBy: 'name ASC');
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  Future<int> insertCategory(Category category) async {
    final db = await instance.database;
    return await db.insert('categories', category.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<int> deleteCategory(int id) async {
    final db = await instance.database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateCategory(Category category) async {
    final db = await instance.database;
    return await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }
}
