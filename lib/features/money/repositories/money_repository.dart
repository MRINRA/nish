import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import '../../../database/app_database.dart';
import '../../../common/utils/date_utils.dart';
import '../../../common/services/log_service.dart';

class MoneyRepository {
  final AppDatabase _db;

  MoneyRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  Future<void> addTransaction({
    required double amount,
    required String type, // 'income' or 'expense'
    required String category,
    String? wallet,
    String? note,
    DateTime? entryTime,
  }) async {
    await _db
        .into(_db.moneyTransactions)
        .insert(
          MoneyTransactionsCompanion(
            entryTime: Value(entryTime ?? DateTime.now()),
            amount: Value(amount),
            type: Value(type),
            category: Value(category),
            wallet: Value(wallet ?? 'Cash'),
            note: Value(note),
          ),
        );
    AppLogService().log(
      'DB_WRITE',
      'Added ${type.toUpperCase()}: ৳$amount ($category)',
    );
  }

  Future<void> updateTransaction(
    int id,
    MoneyTransactionsCompanion companion,
  ) async {
    await (_db.update(
      _db.moneyTransactions,
    )..where((t) => t.id.equals(id))).write(companion);
    AppLogService().log('DB_WRITE', 'Updated Transaction ID: $id');
  }

  Future<void> deleteTransaction(int id) async {
    await (_db.delete(
      _db.moneyTransactions,
    )..where((t) => t.id.equals(id))).go();
    AppLogService().log('DB_WRITE', 'Deleted Transaction ID: $id');
  }

  Stream<List<MoneyTransaction>> watchTransactions({
    DateTime? month,
    String? type,
    String? category,
    String? wallet,
    String? searchQuery,
  }) {
    var query = _db.select(_db.moneyTransactions);

    if (month != null) {
      final start = DateTime(month.year, month.month, 1);
      final end = DateTime(month.year, month.month + 1, 1);
      query.where((t) => t.entryTime.isBiggerOrEqualValue(start));
      query.where((t) => t.entryTime.isSmallerThanValue(end));
    }

    if (type != null) query.where((t) => t.type.equals(type));
    if (category != null) query.where((t) => t.category.equals(category));
    if (wallet != null) query.where((t) => t.wallet.equals(wallet));

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query.where(
        (t) =>
            t.note.like('%$searchQuery%') | t.category.like('%$searchQuery%'),
      );
    }

    return (query..orderBy([
          (t) => OrderingTerm(expression: t.entryTime, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<double> watchMonthlyTotal(DateTime month, String type) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    return (_db.select(_db.moneyTransactions)
          ..where((t) => t.entryTime.isBiggerOrEqualValue(start))
          ..where((t) => t.entryTime.isSmallerThanValue(end))
          ..where((t) => t.type.equals(type)))
        .watch()
        .map((rows) => rows.fold(0.0, (sum, row) => sum + row.amount));
  }

  Stream<double> watchDailyExpenseTotal() {
    final today = AppDateUtils.todayStart();
    final tomorrow = today.add(const Duration(days: 1));

    // Fetch all today's expenses and sum in Dart
    return (_db.select(_db.moneyTransactions)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(today))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(tomorrow))
          ..where((tbl) => tbl.type.equals('expense')))
        .watch()
        .map((rows) {
          final total = rows.fold(0.0, (sum, row) => sum + row.amount);
          debugPrint(
            'DEBUG: Expense Stream emitted: ${rows.length} rows, total: $total',
          );
          return total;
        });
  }

  // --- Categories ---
  Stream<List<BudgetCategory>> watchCategories() {
    return (_db.select(
      _db.budgetCategories,
    )..orderBy([(t) => OrderingTerm(expression: t.name)])).watch();
  }

  Future<void> addCategory(String name, {double? limit}) async {
    await _db
        .into(_db.budgetCategories)
        .insert(
          BudgetCategoriesCompanion(
            name: Value(name),
            monthlyLimit: Value(limit),
          ),
        );
  }

  Future<void> deleteCategory(int id, {String? reassignTo}) async {
    final category = await (_db.select(
      _db.budgetCategories,
    )..where((t) => t.id.equals(id))).getSingle();

    if (reassignTo != null) {
      await (_db.update(_db.moneyTransactions)
            ..where((t) => t.category.equals(category.name)))
          .write(MoneyTransactionsCompanion(category: Value(reassignTo)));
    }

    await (_db.delete(
      _db.budgetCategories,
    )..where((t) => t.id.equals(id))).go();
  }

  // --- Wallets ---
  Stream<List<Wallet>> watchWallets() {
    return (_db.select(
      _db.wallets,
    )..orderBy([(t) => OrderingTerm(expression: t.name)])).watch();
  }

  Future<void> addWallet(String name) async {
    await _db.into(_db.wallets).insert(WalletsCompanion(name: Value(name)));
  }

  // --- Seeding ---
  Future<void> seedDefaults() async {
    final catCount = await _db
        .select(_db.budgetCategories)
        .get()
        .then((l) => l.length);
    if (catCount == 0) {
      final defaults = [
        'Food',
        'Transport',
        'Shopping',
        'Bills',
        'Education',
        'Health',
        'Others',
      ];
      for (final cat in defaults) {
        await addCategory(cat);
      }
    }

    final walletCount = await _db
        .select(_db.wallets)
        .get()
        .then((l) => l.length);
    if (walletCount == 0) {
      await addWallet('Cash');
    }
  }

  // --- Savings Goals ---
  Stream<List<SavingsGoal>> watchSavingsGoals() {
    return (_db.select(_db.savingsGoals)..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Future<void> addSavingsGoal({
    required String title,
    required double targetAmount,
    double currentAmount = 0,
    DateTime? targetDate,
  }) async {
    await _db
        .into(_db.savingsGoals)
        .insert(
          SavingsGoalsCompanion(
            title: Value(title),
            targetAmount: Value(targetAmount),
            currentAmount: Value(currentAmount),
            targetDate: Value(targetDate),
          ),
        );
    AppLogService().log('DB_WRITE', 'Created Savings Goal: $title');
  }

  Future<void> updateGoalAmount(int id, double newAmount) async {
    await (_db.update(_db.savingsGoals)..where((t) => t.id.equals(id))).write(
      SavingsGoalsCompanion(
        currentAmount: Value(newAmount),
        updatedAt: Value(DateTime.now()),
      ),
    );
    AppLogService().log('DB_WRITE', 'Updated Goal Amount for ID: $id');
  }

  Future<void> deleteGoal(int id) async {
    await (_db.delete(_db.savingsGoals)..where((t) => t.id.equals(id))).go();
  }

  // --- Budgets ---
  Stream<List<CategoryBudget>> watchCategoryBudgets(String monthKey) {
    return (_db.select(
      _db.categoryBudgets,
    )..where((t) => t.monthKey.equals(monthKey))).watch();
  }

  Future<void> setCategoryBudget(
    int categoryId,
    String monthKey,
    double amount,
  ) async {
    await _db
        .into(_db.categoryBudgets)
        .insertOnConflictUpdate(
          CategoryBudgetsCompanion(
            categoryId: Value(categoryId),
            monthKey: Value(monthKey),
            limitAmount: Value(amount),
          ),
        );
    AppLogService().log(
      'DB_WRITE',
      'Set Budget for Category ID: $categoryId ($monthKey)',
    );
  }

  Future<void> clearDailyExpenses(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    await (_db.delete(_db.moneyTransactions)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(start))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(end))
          ..where((tbl) => tbl.type.equals('expense')))
        .go();
  }
}
