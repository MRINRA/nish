import 'package:flutter/material.dart';
import 'package:nish/common/theme/app_colors.dart';

class QuickActionGrid extends StatelessWidget {
  final VoidCallback onAddMeal;
  final VoidCallback onAddWater;
  final VoidCallback onWorkoutToggle;
  final VoidCallback onAddExpense;
  final bool isWorkoutDone;

  const QuickActionGrid({
    super.key,
    required this.onAddMeal,
    required this.onAddWater,
    required this.onWorkoutToggle,
    required this.onAddExpense,
    this.isWorkoutDone = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Quick Actions',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.5,
            children: [
              _ActionButton(
                icon: Icons.restaurant,
                label: 'Add Meal',
                color: AppColors.proteinColor,
                onTap: onAddMeal,
              ),
              _ActionButton(
                icon: Icons.water_drop,
                label: 'Add Water',
                color: AppColors.waterColor,
                onTap: onAddWater,
              ),
              _ActionButton(
                icon: isWorkoutDone ? Icons.check_circle : Icons.fitness_center,
                label: isWorkoutDone ? 'Done!' : 'Workout',
                color: isWorkoutDone ? Colors.green : Colors.orange,
                onTap: onWorkoutToggle,
                isOutlined: !isWorkoutDone,
              ),
              _ActionButton(
                icon: Icons.attach_money,
                label: 'Expense',
                color: AppColors.expenseColor,
                onTap: onAddExpense,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isOutlined;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: color),
        label: Text(label, style: TextStyle(color: color)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withAlpha(128)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }

    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
