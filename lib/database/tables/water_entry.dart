import 'package:drift/drift.dart';

/// Water intake log entries.
class WaterEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get entryTime => dateTime()();
  IntColumn get ml => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
