import 'package:drift/drift.dart';

/// Cross-section daily check-in linking workout, routine, and spending.
class DailyCheckins extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().unique()();
  BoolColumn get workoutDone =>
      boolean().withDefault(const Constant(false))();
  IntColumn get routineFollowedScore => integer().nullable()(); // 0-100
  IntColumn get spendingScore => integer().nullable()(); // 0-100
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
