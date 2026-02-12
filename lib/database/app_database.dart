import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// Table imports
import 'tables/user_profile.dart';
import 'tables/food_entry.dart';
import 'tables/water_entry.dart';
import 'tables/workout_plan.dart';
import 'tables/workout_session.dart';
import 'tables/body_metrics.dart';
import 'tables/money_transaction.dart';
import 'tables/budget_category.dart';
import 'tables/savings_goal.dart';
import 'tables/daily_checkin.dart';
import 'tables/routine_item.dart';
import 'tables/wallet.dart';
import 'tables/category_budget.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfiles,
    FoodEntries,
    WaterEntries,
    WorkoutPlans,
    WorkoutSessions,
    BodyMetrics,
    MoneyTransactions,
    BudgetCategories,
    SavingsGoals,
    DailyCheckins,
    RoutineItems,
    Wallets,
    CategoryBudgets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Singleton instance
  static AppDatabase? _instance;

  /// Get the singleton database instance.
  static AppDatabase get instance {
    _instance ??= AppDatabase(_openConnection());
    return _instance!;
  }

  /// Set instance for testing
  static void setInstance(AppDatabase db) {
    _instance = db;
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(userProfiles, userProfiles.waterGoalMl);
          await m.addColumn(userProfiles, userProfiles.isSetupComplete);
        }
        if (from < 3) {
          await m.createTable(wallets);
          await m.createTable(categoryBudgets);

          // Add walletId and categoryId to moneyTransactions if they don't exist
          // MoneyTransactions currently has text category and nullable text wallet.
          // We'll keep them as text for now to avoid breaking existing data,
          // but we might want to migrate them to IDs later.
          // The request said "Add tables if missing", so I'll just add the tables first.
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'nish.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
