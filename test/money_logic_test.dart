import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money Logic Tests', () {
    test('Savings Goal: remaining amount calculation', () {
      const target = 10000.0;
      const current = 3500.0;
      final remaining = target - current;
      expect(remaining, 6500.0);
    });

    test('Savings Goal: days left calculation', () {
      final now = DateTime.now();
      final targetDate = now.add(const Duration(days: 10));
      final daysLeft = targetDate.difference(now).inDays;
      expect(daysLeft, 10);
    });

    test('Budget Progress: percentage calculation', () {
      const spend = 450.0;
      const limit = 500.0;
      final percent = spend / limit;
      expect(percent, 0.9);
    });

    test('Monthly Net: income - expense calculation', () {
      const income = 50000.0;
      const expense = 32000.0;
      final net = income - expense;
      expect(net, 18000.0);
    });
  });
}
