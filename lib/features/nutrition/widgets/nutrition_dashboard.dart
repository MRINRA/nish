import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/features/nutrition/controllers/nutrition_controller.dart';
import '../../../common/theme/nish_tokens.dart';
import 'add_meal_sheet.dart';

class NutritionDashboard extends StatelessWidget {
  const NutritionDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NutritionController>(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: NishTokens.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: NishTokens.shadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MacroRing(
                label: 'Protein',
                value: controller.todayProtein,
                target: controller.targetProteinG,
                unit: 'g',
                color: NishTokens.primary,
              ),
              _MacroRing(
                label: 'Calories',
                value: controller.todayCalories,
                target: controller.targetCalories,
                unit: 'kcal',
                color: Colors.orangeAccent,
              ),
              StreamBuilder<int>(
                stream: controller.dailyWater,
                initialData: 0,
                builder: (context, snapshot) {
                  return _MacroRing(
                    label: 'Water',
                    value: (snapshot.data ?? 0).toDouble(),
                    target: controller.targetWaterMl.toDouble(),
                    unit: 'ml',
                    color: Colors.cyanAccent,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _QuickAddButton(
                  icon: Icons.restaurant,
                  label: 'Meal',
                  color: NishTokens.primary,
                  onTap: () => _showAddMeal(context),
                ),
                const SizedBox(width: 12),
                _QuickAddButton(
                  icon: Icons.local_drink,
                  label: '250ml',
                  color: Colors.cyanAccent,
                  onTap: () => _quickAddWater(context, controller, 250),
                ),
                const SizedBox(width: 12),
                _QuickAddButton(
                  icon: Icons.egg_outlined,
                  label: '+Egg',
                  color: Colors.orangeAccent,
                  onTap: () =>
                      _quickAddMeal(context, controller, 'Boiled Egg', 6, 70),
                ),
                const SizedBox(width: 12),
                _QuickAddButton(
                  icon: Icons.coffee_outlined,
                  label: '+Milk',
                  color: Colors.blueAccent,
                  onTap: () =>
                      _quickAddMeal(context, controller, 'Milk 250ml', 8, 150),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _quickAddWater(
    BuildContext context,
    NutritionController controller,
    int ml,
  ) {
    controller.addWater(ml);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${ml}ml water!'),
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.cyan.shade900,
      ),
    );
  }

  void _quickAddMeal(
    BuildContext context,
    NutritionController controller,
    String name,
    double p,
    double cal,
  ) {
    controller.addMeal(name: name, protein: p, calories: cal);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $name!'),
        duration: const Duration(seconds: 1),
        backgroundColor: NishTokens.primary,
      ),
    );
  }

  void _showAddMeal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddMealSheet(),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAddButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(50)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroRing extends StatelessWidget {
  final String label;
  final double value;
  final double target;
  final String unit;
  final Color color;

  const _MacroRing({
    required this.label,
    required this.value,
    required this.target,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / target).clamp(0.0, 1.0);
    return Column(
      children: [
        SizedBox(
          height: 70,
          width: 70,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                backgroundColor: color.withAlpha(20),
                color: color,
                strokeCap: StrokeCap.round,
              ),
              Center(
                child: Text(
                  '${value.toInt()}',
                  style: const TextStyle(
                    color: NishTokens.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            color: NishTokens.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          'Target: ${target.toInt()} $unit',
          style: const TextStyle(color: NishTokens.textMuted, fontSize: 10),
        ),
      ],
    );
  }
}
