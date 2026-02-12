import 'package:flutter_test/flutter_test.dart';
import 'package:nish/features/money/repositories/money_repository.dart';
import 'package:drift/native.dart';
import 'package:nish/database/app_database.dart';

void main() {
  late AppDatabase db;
  late MoneyRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstance(db);
    repo = MoneyRepository(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Money Aggregation Tests', () {
    test('Calculates monthly totals correctly', () async {
      final now = DateTime.now();

      // Add transactions
      await repo.addTransaction(
        amount: 1000,
        type: 'income',
        category: 'Salary',
        entryTime: now,
      );
      await repo.addTransaction(
        amount: 500,
        type: 'income',
        category: 'Bonus',
        entryTime: now,
      );
      await repo.addTransaction(
        amount: 300,
        type: 'expense',
        category: 'Food',
        entryTime: now,
      );
      await repo.addTransaction(
        amount: 200,
        type: 'expense',
        category: 'Bills',
        entryTime: now,
      );

      // Add a transaction in another month
      final lastMonth = DateTime(now.year, now.month - 1, 1);
      await repo.addTransaction(
        amount: 1000,
        type: 'income',
        category: 'Old',
        entryTime: lastMonth,
      );

      // Verify current month totals
      final income = await repo.watchMonthlyTotal(now, 'income').first;
      final expense = await repo.watchMonthlyTotal(now, 'expense').first;

      expect(income, 1500.0);
      expect(expense, 500.0);
    });
  });
}
