import 'package:drift/drift.dart';

/// Individual workout session log.
class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  IntColumn get planId => integer().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get durationMinutes => integer().nullable()();
  IntColumn get rpe => integer().nullable()(); // 1-10 RPE scale
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
