class SavingsLogic {
  /// Returns the remaining amount to reach the target.
  static double getRemaining(double target, double current) {
    final remaining = target - current;
    return remaining > 0 ? remaining : 0.0;
  }

  /// Returns the number of days left until the target date.
  /// If no date is set or date is in the past, returns 0.
  static int getDaysLeft(DateTime? targetDate) {
    if (targetDate == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);

    final diff = target.difference(today).inDays;
    return diff > 0 ? diff : 0;
  }

  /// Returns the amount needed per day to reach the target by the target date.
  /// Returns 0 if already reached or no time left.
  static double getDailyNeeded(
    double target,
    double current,
    DateTime? targetDate,
  ) {
    final remaining = getRemaining(target, current);
    if (remaining <= 0) return 0.0;

    final days = getDaysLeft(targetDate);
    if (days <= 0) return 0.0;

    return remaining / days;
  }

  /// Returns progress percentage (0.0 to 1.0).
  static double getProgress(double target, double current) {
    if (target <= 0) return 1.0;
    final progress = current / target;
    return progress.clamp(0.0, 1.0);
  }
}
