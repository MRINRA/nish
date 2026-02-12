import 'dart:math';
import 'package:nish/common/utils/date_utils.dart';
import '../../features/money/repositories/money_repository.dart';
import '../../database/app_database.dart';
import '../../features/nutrition/repositories/nutrition_repository.dart';
import '../../features/today/repositories/daily_checkin_repository.dart';

class DataUtility {
  static final MoneyRepository _moneyRepo = MoneyRepository();
  static final NutritionRepository _nutritionRepo = NutritionRepository();
  static final DailyCheckinRepository _dailyRepo = DailyCheckinRepository();

  /// Adds sample entries without overwriting existing data.
  static Future<void> seedDemoData() async {
    final random = Random();

    // 1. Seed Water
    for (int i = 0; i < 3; i++) {
      await _nutritionRepo.addWater(250 + (random.nextInt(2) * 250));
    }

    // 2. Seed Meals
    final meals = [
      {'name': 'Chicken Breast', 'cals': 165.0, 'prot': 31.0},
      {'name': 'Oatmeal', 'cals': 150.0, 'prot': 6.0},
      {'name': 'Protein Shake', 'cals': 120.0, 'prot': 24.0},
    ];
    for (var m in meals) {
      await _nutritionRepo.addMeal(
        name: m['name'] as String,
        calories: m['cals'] as double,
        protein: m['prot'] as double,
      );
    }

    // 3. Seed Expenses
    final expenses = [
      {'name': 'Coffee', 'amount': 150.0, 'cat': 'Food'},
      {'name': 'Uber', 'amount': 250.0, 'cat': 'Transport'},
      {'name': 'Medicine', 'amount': 120.0, 'cat': 'Other'},
    ];
    for (var e in expenses) {
      await _moneyRepo.addTransaction(
        amount: e['amount'] as double,
        type: 'expense',
        category: e['cat'] as String,
        note: e['name'] as String,
      );
    }

    // 4. Toggle Workout occasionally
    if (random.nextBool()) {
      final checkin = await _dailyRepo.getTodayCheckin();
      await _dailyRepo.toggleWorkoutDone(checkin.id, false);
    }
  }

  /// Destructive reset for today's data only.
  static Future<void> resetTodayOnly() async {
    final today = AppDateUtils.todayStart();
    await _nutritionRepo.clearDailyFood(today);
    await _nutritionRepo.clearDailyWater(today);
    await _moneyRepo.clearDailyExpenses(today);
    await _dailyRepo.resetDailyCheckin(today);
  }

  /// Wipe ALL app data.
  static Future<void> resetAllData() async {
    // This assumes repository or DB has a way to clear everything.
    // For now, we manually clear major tables via repos or direct DB access if possible.
    // Nish uses AppDatabase.instance
    final db = AppDatabase.instance;
    await db.customStatement('DELETE FROM money_transactions');
    await db.customStatement('DELETE FROM food_entries');
    await db.customStatement('DELETE FROM water_entries');
    await db.customStatement('DELETE FROM daily_checkins');
    await db.customStatement('DELETE FROM savings_goals');
    await db.customStatement('UPDATE user_profiles SET is_setup_complete = 0');
  }
}
