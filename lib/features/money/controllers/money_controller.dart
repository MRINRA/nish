import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../repositories/money_repository.dart';
import '../../../database/app_database.dart';

class MoneyController extends ChangeNotifier {
  final MoneyRepository _moneyRepo;

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  List<MoneyTransaction> _monthTransactions = [];
  double _monthlyIncome = 0;
  double _monthlyExpense = 0;
  List<BudgetCategory> _categories = [];
  List<Wallet> _wallets = [];
  List<SavingsGoal> _savingsGoals = [];
  List<CategoryBudget> _monthlyBudgets = [];
  double _totalBalance = 0;
  bool _isSaving = false;

  DateTime get selectedMonth => _selectedMonth;
  String get monthKey => DateFormat('yyyy-MM').format(_selectedMonth);
  List<MoneyTransaction> get monthTransactions => _monthTransactions;
  double get monthlyIncome => _monthlyIncome;
  double get monthlyExpense => _monthlyExpense;
  double get netIncome => _monthlyIncome - _monthlyExpense;
  List<BudgetCategory> get categories => _categories;
  List<Wallet> get wallets => _wallets;
  List<SavingsGoal> get savingsGoals => _savingsGoals;
  List<CategoryBudget> get monthlyBudgets => _monthlyBudgets;
  double get totalBalance => _totalBalance;
  bool get isSaving => _isSaving;

  final List<StreamSubscription> _subscriptions = [];

  MoneyController({MoneyRepository? moneyRepo})
    : _moneyRepo = moneyRepo ?? MoneyRepository() {
    _init();
  }

  void _init() async {
    await _moneyRepo.seedDefaults();
    _refreshListeners();
  }

  void _refreshListeners() {
    for (var s in _subscriptions) {
      s.cancel();
    }
    _subscriptions.clear();

    // 1. Transactions for selected month
    _subscriptions.add(
      _moneyRepo.watchTransactions(month: _selectedMonth).listen((data) {
        _monthTransactions = data;
        notifyListeners();
      }),
    );

    // 2. Monthly Income
    _subscriptions.add(
      _moneyRepo.watchMonthlyTotal(_selectedMonth, 'income').listen((val) {
        _monthlyIncome = val;
        notifyListeners();
      }),
    );

    // 3. Monthly Expense
    _subscriptions.add(
      _moneyRepo.watchMonthlyTotal(_selectedMonth, 'expense').listen((val) {
        _monthlyExpense = val;
        notifyListeners();
      }),
    );

    // 4. Categories
    _subscriptions.add(
      _moneyRepo.watchCategories().listen((data) {
        _categories = data;
        notifyListeners();
      }),
    );

    // 5. Wallets
    _subscriptions.add(
      _moneyRepo.watchWallets().listen((data) {
        _wallets = data;
        notifyListeners();
      }),
    );

    // 6. Savings Goals
    _subscriptions.add(
      _moneyRepo.watchSavingsGoals().listen((data) {
        _savingsGoals = data;
        notifyListeners();
      }),
    );

    // 7. Monthly Budgets
    _subscriptions.add(
      _moneyRepo.watchCategoryBudgets(monthKey).listen((data) {
        _monthlyBudgets = data;
        notifyListeners();
      }),
    );

    // 8. Total Balance (watch all transactions)
    _subscriptions.add(
      _moneyRepo.watchTransactions().listen((data) {
        double bal = 0;
        for (final tx in data) {
          if (tx.type == 'income') {
            bal += tx.amount;
          } else {
            bal -= tx.amount;
          }
        }
        _totalBalance = bal;
        notifyListeners();
      }),
    );
  }

  void setMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    _refreshListeners();
    notifyListeners();
  }

  // --- Transaction Actions ---
  Future<void> addTransaction({
    required double amount,
    required String type,
    required String category,
    String? wallet,
    String? note,
    DateTime? entryTime,
  }) async {
    if (amount <= 0) throw Exception('Amount must be greater than 0');
    if (_isSaving) return;

    _isSaving = true;
    notifyListeners();
    try {
      await _moneyRepo.addTransaction(
        amount: amount,
        type: type,
        category: category,
        wallet: wallet,
        note: note,
        entryTime: entryTime,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    await _moneyRepo.deleteTransaction(id);
  }

  // --- Savings Actions ---
  Future<void> addSavingsGoal(
    String title,
    double target,
    DateTime? date,
  ) async {
    await _moneyRepo.addSavingsGoal(
      title: title,
      targetAmount: target,
      targetDate: date,
    );
  }

  Future<void> adjustGoal(int id, double delta) async {
    final goal = _savingsGoals.firstWhere((g) => g.id == id);
    await _moneyRepo.updateGoalAmount(id, goal.currentAmount + delta);
  }

  // --- Budget Actions ---
  Future<void> setBudget(int categoryId, double amount) async {
    await _moneyRepo.setCategoryBudget(categoryId, monthKey, amount);
  }

  // --- Categories ---
  Future<void> addCategory(String name) async {
    await _moneyRepo.addCategory(name);
  }

  Future<void> deleteCategory(int id, {String? reassignTo}) async {
    await _moneyRepo.deleteCategory(id, reassignTo: reassignTo);
  }

  // --- Wallet Actions ---
  Future<void> addWallet(String name) async {
    await _moneyRepo.addWallet(name);
  }

  // Statistics
  Map<String, double> getSpendByCategory() {
    final Map<String, double> spend = {};
    for (final tx in _monthTransactions) {
      if (tx.type == 'expense') {
        spend[tx.category] = (spend[tx.category] ?? 0) + tx.amount;
      }
    }
    return spend;
  }

  @override
  void dispose() {
    for (var s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }
}
