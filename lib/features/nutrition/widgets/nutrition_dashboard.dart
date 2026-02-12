import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:nish/features/nutrition/controllers/nutrition_controller.dart';
import 'package:nish/database/app_database.dart';

class NutritionDashboard extends StatelessWidget {
  const NutritionDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NutritionController>(context);

    // Calculate macros from list of today's entries
    return StreamBuilder<List<FoodEntry>>(
      stream: controller.dailyFoodEntries, // Need to add this getter to controller
      builder: (context, snapshot) {
        final entries = snapshot.data ?? [];
        
        final double totalProtein = entries.fold(0, (sum, e) => sum + e.proteinG);
        final double totalCalories = entries.fold(0, (sum, e) => sum + (e.calories ?? 0));
        
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MacroRing(
                      label: 'Protein',
                      value: totalProtein,
                      target: controller.targetProteinG,
                      unit: 'g',
                      color: Colors.blueAccent,
                    ),
                    _MacroRing(
                      label: 'Calories',
                      value: totalCalories,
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
                      }
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _showAddMeal(context, controller),
                        icon: const Icon(Icons.restaurant),
                        label: const Text('Meal'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => _showAddWater(context, controller),
                        icon: const Icon(Icons.local_drink),
                        label: const Text('250ml'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                         onPressed: () => controller.addMeal(name: 'Boiled Egg', protein: 6, calories: 70),
                         child: const Text('+Egg'),
                      ),
                       const SizedBox(width: 8),
                      OutlinedButton(
                         onPressed: () => controller.addMeal(name: 'Milk 250ml', protein: 8, calories: 150),
                         child: const Text('+Milk'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  void _showAddWater(BuildContext context, NutritionController controller) {
      controller.addWater(250);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added 250ml water'), duration: Duration(seconds: 1)),
      );
  }

  void _showAddMeal(BuildContext context, NutritionController controller) {
      // TODO: Show comprehensive add meal sheet
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => const AddMealSheet(), // Need to implement
      );
  }
}

class AddMealSheet extends StatefulWidget {
  final FoodEntry? entry;
  const AddMealSheet({super.key, this.entry});
  @override
  State<AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<AddMealSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatController;
  late final TextEditingController _calController;
  late final TextEditingController _notesController;
  late final TextEditingController _tagsController;
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.entry?.itemName);
    _proteinController = TextEditingController(text: widget.entry?.proteinG.toString());
    _carbsController = TextEditingController(text: widget.entry?.carbsG.toString());
    _fatController = TextEditingController(text: widget.entry?.fatG.toString());
    _calController = TextEditingController(text: widget.entry?.calories?.toString());
    _notesController = TextEditingController(text: widget.entry?.notes);
    _tagsController = TextEditingController(text: widget.entry?.tags);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NutritionController>(context, listen: false);
    
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16, right: 16, top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.entry == null ? 'Add Meal' : 'Edit Meal', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Food Name', border: OutlineInputBorder()),
              autofocus: widget.entry == null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _proteinController,
                    decoration: const InputDecoration(labelText: 'Protein (g)', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _calController,
                    decoration: const InputDecoration(labelText: 'Calories', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _carbsController,
                    decoration: const InputDecoration(labelText: 'Carbs (g)', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _fatController,
                    decoration: const InputDecoration(labelText: 'Fat (g)', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(labelText: 'Tags (comma separated)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final name = _nameController.text.trim();
                if (name.isEmpty) return;
                
                final p = double.tryParse(_proteinController.text) ?? 0;
                final carbs = double.tryParse(_carbsController.text) ?? 0;
                final fat = double.tryParse(_fatController.text) ?? 0;
                final c = double.tryParse(_calController.text);
                final notes = _notesController.text.trim();
                final tags = _tagsController.text.trim();
                
                if (widget.entry == null) {
                  controller.addMeal(
                    name: name, 
                    protein: p, 
                    calories: c,
                    carbs: carbs,
                    fat: fat,
                    notes: notes,
                    tags: tags,
                  );
                } else {
                  controller.updateMeal(
                    widget.entry!.copyWith(
                      itemName: name,
                      proteinG: p,
                      calories: Value(c),
                      carbsG: carbs,
                      fatG: fat,
                      notes: Value(notes),
                      tags: Value(tags),
                    ),
                  );
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(widget.entry == null ? 'Meal Added' : 'Meal Updated')),
                );
              },
              child: Text(widget.entry == null ? 'Save Meal' : 'Update Meal'),
            ),
            const SizedBox(height: 32),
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
          height: 80,
          width: 80,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                backgroundColor: color.withOpacity(0.2),
                color: color,
              ),
              Center(
                child: Text(
                  '${value.toInt()}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text('/ ${target.toInt()} $unit', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
      ],
    );
  }
}
