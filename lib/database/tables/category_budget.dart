import 'package:drift/drift.dart';
import 'budget_category.dart';

class CategoryBudgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(BudgetCategories, #id)();
  TextColumn get monthKey => text()(); // Format: YYYY-MM
  RealColumn get limitAmount => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {categoryId, monthKey}
      ];
}
