import 'package:drift/drift.dart';
import '../../../database/app_database.dart';
import '../../../common/utils/date_utils.dart';
import '../../../common/services/log_service.dart';

class DailyCheckinRepository {
  final AppDatabase _db;

  DailyCheckinRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  /// Get today's checkin or create if not exists.
  Future<DailyCheckin> getTodayCheckin() async {
    final today = AppDateUtils.todayStart();
    
    // First try to find existing
    final existing = await (_db.select(_db.dailyCheckins)
          ..where((tbl) => tbl.date.equals(today)))
        .getSingleOrNull();

    if (existing != null) return existing;

    // Create new (handle race condition with insertOnConflictUpdate or similar logic if supported, 
    // but strict insert is safer for now if we catch constraints, but here we just check again).
    // For simplicity in this skeleton, we just insert.
    try {
      final id = await _db.into(_db.dailyCheckins).insert(
            DailyCheckinsCompanion(
              date: Value(today),
              workoutDone: const Value(false),
              routineFollowedScore: const Value(0),
              spendingScore: const Value(0),
              notes: const Value('[]'), 
            ),
          );

      return (await (_db.select(_db.dailyCheckins)
            ..where((tbl) => tbl.id.equals(id)))
          .getSingle());
    } catch (e) {
      // If insert failed (e.g. unique constraint), fetch again
      return (await (_db.select(_db.dailyCheckins)
            ..where((tbl) => tbl.date.equals(today)))
          .getSingle());
    }
  }

  /// Toggle workout done status.
  Future<void> toggleWorkoutDone(int id, bool currentStatus) async {
    await (_db.update(_db.dailyCheckins)
          ..where((tbl) => tbl.id.equals(id)))
        .write(DailyCheckinsCompanion(workoutDone: Value(!currentStatus)));
    AppLogService().log('DB_WRITE', 'Toggled Workout: ${!currentStatus}');
  }

  /// Update routine completed items (ids stored in notes as JSON) and update score.
  Future<void> updateRoutineItems(int id, List<int> completedIds, int score) async {
    await (_db.update(_db.dailyCheckins)
          ..where((tbl) => tbl.id.equals(id)))
        .write(DailyCheckinsCompanion(
          notes: Value(completedIds.toString()),
          routineFollowedScore: Value(score),
        ));
  }

  Stream<List<DailyCheckin>> watchWeeklyCheckins() {
    final end = AppDateUtils.todayStart().add(const Duration(days: 1));
    final start = end.subtract(const Duration(days: 7));
    
    return (_db.select(_db.dailyCheckins)
          ..where((tbl) => tbl.date.isBiggerOrEqualValue(start))
          ..where((tbl) => tbl.date.isSmallerThanValue(end))
          ..orderBy([(t) => OrderingTerm(expression: t.date)]))
        .watch();
  }

  Future<void> resetDailyCheckin(DateTime date) async {
    final today = DateTime(date.year, date.month, date.day);
    
    await (_db.update(_db.dailyCheckins)
      ..where((tbl) => tbl.date.equals(today)))
      .write(const DailyCheckinsCompanion(
        workoutDone: Value(false),
        routineFollowedScore: Value(0),
        spendingScore: Value(0),
        notes: Value('[]'),
      ));
  }

  Stream<DailyCheckin?> watchTodayCheckin() {
    final today = AppDateUtils.todayStart();
    return (_db.select(_db.dailyCheckins)
          ..where((tbl) => tbl.date.equals(today)))
        .watchSingleOrNull();
  }
}
