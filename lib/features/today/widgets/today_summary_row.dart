import 'package:flutter/material.dart';
import '../../../../common/theme/app_colors.dart';

class TodaySummaryRow extends StatelessWidget {
  final int mealsCount;
  final int waterMl;
  final double expenseTotal;
  final bool isWorkoutDone;

  const TodaySummaryRow({
    super.key,
    required this.mealsCount,
    required this.waterMl,
    required this.expenseTotal,
    required this.isWorkoutDone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _SummaryItem(
              icon: Icons.restaurant,
              value: '$mealsCount',
              label: 'Meals',
              color: AppColors.proteinColor,
            ),
            _SummaryItem(
              icon: Icons.local_drink,
              value: '${waterMl}ml',
              label: 'Water',
              color: AppColors.waterColor,
            ),
             _SummaryItem(
              icon: Icons.fitness_center,
              value: isWorkoutDone ? 'Done' : '-',
              label: 'Workout',
              color: isWorkoutDone ? Colors.green : Colors.grey,
            ),
            _SummaryItem(
              icon: Icons.attach_money,
              value: '${expenseTotal.toInt()}',
              label: 'Exp',
              color: AppColors.expenseColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
