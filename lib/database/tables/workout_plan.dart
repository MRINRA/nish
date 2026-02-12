import 'package:drift/drift.dart';

/// Workout plan template with exercises stored as JSON.
class WorkoutPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get sourceLink => text().nullable()(); // e.g. YouTube URL
  TextColumn get scheduleDays => text().nullable()(); // JSON array of day names
  TextColumn get exercisesJson => text().withDefault(
    const Constant('[]'),
  )(); // JSON array of exercise objects
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
