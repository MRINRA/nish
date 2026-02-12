import 'package:drift/drift.dart';
import '../../../database/app_database.dart';
import '../../../common/utils/date_utils.dart';
import '../../../common/services/log_service.dart';

class NutritionRepository {
  final AppDatabase _db;

  NutritionRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  Future<void> addWater(int ml) async {
    await _db
        .into(_db.waterEntries)
        .insert(
          WaterEntriesCompanion(
            entryTime: Value(DateTime.now()),
            ml: Value(ml),
          ),
        );
    AppLogService().log('DB_WRITE', 'Added Water: $ml ml');
  }

  Future<void> addMeal({
    required String name,
    double? calories,
    double protein = 0,
    double carbs = 0,
    double fat = 0,
    bool isFavorite = false,
    String? notes,
    String? tags,
  }) async {
    await _db
        .into(_db.foodEntries)
        .insert(
          FoodEntriesCompanion(
            entryTime: Value(DateTime.now()),
            itemName: Value(name),
            calories: Value(calories),
            proteinG: Value(protein),
            carbsG: Value(carbs),
            fatG: Value(fat),
            isFavorite: Value(isFavorite),
            notes: Value(notes),
            tags: Value(tags),
          ),
        );
    AppLogService().log('DB_WRITE', 'Added Meal: $name');
  }

  Future<void> updateFoodEntry(FoodEntry entry) async {
    await _db.update(_db.foodEntries).replace(entry);
  }

  Future<void> deleteFoodEntry(int id) async {
    await (_db.delete(_db.foodEntries)..where((t) => t.id.equals(id))).go();
  }

  Future<void> deleteWaterEntry(int id) async {
    await (_db.delete(_db.waterEntries)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<FoodEntry>> watchRecentMeals() {
    // Return let's say last 20 entries
    return (_db.select(_db.foodEntries)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.entryTime, mode: OrderingMode.desc),
          ])
          ..limit(20))
        .watch();
  }

  Stream<List<FoodEntry>> watchFavorites() {
    return (_db.select(_db.foodEntries)..where((t) => t.isFavorite.equals(true))
        // Distinct by name? Drift doesn't support distinct easy on all columns,
        // but we want unique favorite items.
        // For now, simpler: user manually toggles favorite on entries.
        // We might want a separate Favorites table but User Request said "mark food as favorite".
        )
        .watch();
  }

  Stream<int> watchDailyWaterTotal() {
    final today = AppDateUtils.todayStart();
    final tomorrow = today.add(const Duration(days: 1));

    // Simplify: Fetch all rows for today and sum in Dart
    return (_db.select(_db.waterEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(today))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(tomorrow)))
        .watch()
        .map((rows) => rows.fold(0, (sum, row) => sum + row.ml));
  }

  Stream<Map<String, double>> watchDailyMacros() {
    final today = AppDateUtils.todayStart();
    final tomorrow = today.add(const Duration(days: 1));

    return (_db.select(_db.foodEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(today))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(tomorrow)))
        .watch()
        .map((rows) {
          double protein = 0;
          double carbs = 0;
          double fat = 0;
          double calories = 0;

          for (final row in rows) {
            protein += row.proteinG;
            carbs += row.carbsG;
            fat += row.fatG;
            calories += (row.calories ?? 0);
          }

          return {
            'protein': protein,
            'carbs': carbs,
            'fat': fat,
            'calories': calories,
          };
        });
  }

  Stream<List<WaterEntry>> watchDailyWaterEntries() {
    final today = AppDateUtils.todayStart();
    final tomorrow = today.add(const Duration(days: 1));

    return (_db.select(_db.waterEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(today))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(tomorrow))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.entryTime, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Stream<int> watchDailyFoodCount() {
    final today = AppDateUtils.todayStart();
    final tomorrow = today.add(const Duration(days: 1));

    return (_db.select(_db.foodEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(today))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(tomorrow)))
        .watch()
        .map((list) => list.length);
  }

  Stream<List<FoodEntry>> watchDailyFoodEntries() {
    final today = AppDateUtils.todayStart();
    final tomorrow = today.add(const Duration(days: 1));

    return (_db.select(_db.foodEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(today))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(tomorrow))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.entryTime, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<void> clearDailyFood(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    await (_db.delete(_db.foodEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(start))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(end)))
        .go();
  }

  Future<void> clearDailyWater(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    await (_db.delete(_db.waterEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(start))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(end)))
        .go();
  }

  Stream<List<FoodEntry>> watchWeeklyFoodEntries() {
    final end = AppDateUtils.todayStart().add(const Duration(days: 1));
    final start = end.subtract(const Duration(days: 7));

    return (_db.select(_db.foodEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(start))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(end))
          ..orderBy([(t) => OrderingTerm(expression: t.entryTime)]))
        .watch();
  }

  Stream<List<WaterEntry>> watchWeeklyWaterEntries() {
    final end = AppDateUtils.todayStart().add(const Duration(days: 1));
    final start = end.subtract(const Duration(days: 7));

    return (_db.select(_db.waterEntries)
          ..where((tbl) => tbl.entryTime.isBiggerOrEqualValue(start))
          ..where((tbl) => tbl.entryTime.isSmallerThanValue(end))
          ..orderBy([(t) => OrderingTerm(expression: t.entryTime)]))
        .watch();
  }
}
