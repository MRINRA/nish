import 'package:flutter_test/flutter_test.dart';
import 'package:nish/features/money/utils/savings_logic.dart';

void main() {
  group('SavingsLogic Tests', () {
    test('getRemaining returns correct amount', () {
      expect(SavingsLogic.getRemaining(1000, 400), 600.0);
      expect(SavingsLogic.getRemaining(1000, 1200), 0.0);
    });

    test('getDaysLeft returns correct count', () {
      final now = DateTime.now();
      final target = now.add(const Duration(days: 10));
      expect(SavingsLogic.getDaysLeft(target), 10);

      final past = now.subtract(const Duration(days: 5));
      expect(SavingsLogic.getDaysLeft(past), 0);

      expect(SavingsLogic.getDaysLeft(null), 0);
    });

    test('getDailyNeeded returns correct daily target', () {
      final now = DateTime.now();
      final targetDate = now.add(const Duration(days: 10));
      // 1000 target, 0 current, 10 days = 100/day
      expect(SavingsLogic.getDailyNeeded(1000, 0, targetDate), 100.0);

      // 1000 target, 500 current, 10 days = 50/day
      expect(SavingsLogic.getDailyNeeded(1000, 500, targetDate), 50.0);

      // Target already reached
      expect(SavingsLogic.getDailyNeeded(1000, 1000, targetDate), 0.0);

      // No time left but target not reached
      expect(
        SavingsLogic.getDailyNeeded(
          1000,
          500,
          now.subtract(const Duration(days: 1)),
        ),
        0.0,
      );
    });

    test('getProgress returns clamped percentage', () {
      expect(SavingsLogic.getProgress(1000, 500), 0.5);
      expect(SavingsLogic.getProgress(1000, 1500), 1.0);
      expect(SavingsLogic.getProgress(1000, -100), 0.0);
      expect(SavingsLogic.getProgress(0, 500), 1.0); // Edge case: zero target
    });
  });
}
