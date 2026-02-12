import 'package:drift/drift.dart';

/// User profile with goals and preferences.
class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().nullable()();
  IntColumn get age => integer().nullable()();
  RealColumn get heightCm => real()();
  RealColumn get startingWeightKg => real()();
  RealColumn get currentWeightKg => real()();
  RealColumn get weightGoalKg => real().nullable()();
  RealColumn get proteinGoalG => real().nullable()();
  RealColumn get waterGoalMl => real().withDefault(const Constant(2000.0))();
  RealColumn get savingsGoal => real().nullable()();
  TextColumn get preferredLanguage =>
      text().withDefault(const Constant('en'))();
  BoolColumn get isSetupComplete =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
