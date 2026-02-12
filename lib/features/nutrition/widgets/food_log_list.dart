import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/features/nutrition/controllers/nutrition_controller.dart';
import 'package:nish/database/app_database.dart';
import 'add_meal_sheet.dart';

class FoodLogList extends StatelessWidget {
  const FoodLogList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NutritionController>(context);

    // We need a stream of Today's entries.
    // Controller currently exposes recentMeals (limit 20).
    // Let's use that for now or update controller to use watchDailyFoodEntries.
    // I updated Repo in previous step, need to update Controller to expose it.

    return StreamBuilder<List<FoodEntry>>(
      stream: controller.dailyFoodEntries,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final entries = snapshot.data!;

        if (entries.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(child: Text('No food logged yet.')),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange.shade800,
                child: Text(
                  entry.itemName[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(entry.itemName),
              subtitle: Text(
                '${entry.calories?.toStringAsFixed(0) ?? 0} kcal | ${entry.proteinG.toStringAsFixed(1)}g P | ${entry.carbsG.toStringAsFixed(1)}g C | ${entry.fatG.toStringAsFixed(1)}g F',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () => _confirmDelete(context, controller, entry),
              ),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (context) => AddMealSheet(entry: entry),
                );
              },
            );
          },
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    NutritionController controller,
    FoodEntry entry,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: Text('Are you sure you want to delete ${entry.itemName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteMeal(entry.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Entry deleted')));
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
