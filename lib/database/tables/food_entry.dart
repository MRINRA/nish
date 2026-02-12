import 'package:drift/drift.dart';

/// Individual food/meal log entry with macros.
class FoodEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get entryTime => dateTime()();
  TextColumn get itemName => text()();
  RealColumn get calories => real().nullable()();
  RealColumn get proteinG => real().withDefault(const Constant(0))();
  RealColumn get carbsG => real().withDefault(const Constant(0.0))();
  RealColumn get fatG => real().withDefault(const Constant(0.0))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  TextColumn get tags =>
      text().nullable()(); // comma-separated: home, canteen, etc.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
