import 'package:drift/drift.dart';

/// Body metrics: weight, waist, sleep, mood, energy.
class BodyMetrics extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  RealColumn get weightKg => real()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get sleepHours => real().nullable()();
  IntColumn get mood => integer().nullable()(); // 1-5
  IntColumn get energy => integer().nullable()(); // 1-5
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
