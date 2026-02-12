import 'package:drift/drift.dart';

/// Financial transaction (income or expense).
class MoneyTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get entryTime => dateTime()();
  RealColumn get amount => real()();
  TextColumn get type => text()(); // 'income' or 'expense'
  TextColumn get category => text().withDefault(const Constant('general'))();
  TextColumn get wallet => text().nullable()(); // wallet/account name
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
