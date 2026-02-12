import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' show Value;
import '../controllers/nutrition_controller.dart';
import '../../../database/app_database.dart';
import '../../../common/theme/nish_tokens.dart';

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
    _proteinController = TextEditingController(
      text: widget.entry?.proteinG.toString(),
    );
    _carbsController = TextEditingController(
      text: widget.entry?.carbsG.toString(),
    );
    _fatController = TextEditingController(text: widget.entry?.fatG.toString());
    _calController = TextEditingController(
      text: widget.entry?.calories?.toString(),
    );
    _notesController = TextEditingController(text: widget.entry?.notes);
    _tagsController = TextEditingController(text: widget.entry?.tags);
  }

  void _fillFromRecent(FoodEntry entry) {
    setState(() {
      _nameController.text = entry.itemName;
      _proteinController.text = entry.proteinG.toString();
      _carbsController.text = entry.carbsG.toString();
      _fatController.text = entry.fatG.toString();
      _calController.text = entry.calories?.toString() ?? '';
      _tagsController.text = entry.tags ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NutritionController>(context, listen: false);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      decoration: const BoxDecoration(
        color: NishTokens.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.entry == null ? 'Log Meal' : 'Edit Meal',
                  style: const TextStyle(
                    color: NishTokens.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: NishTokens.textSecondary,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Food Name',
                hintText: 'e.g. Chicken Breast',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: NishTokens.textPrimary),
              autofocus: widget.entry == null,
            ),
            const SizedBox(height: 12),

            if (widget.entry == null) ...[
              const Text(
                'Recent Foods',
                style: TextStyle(
                  color: NishTokens.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: StreamBuilder<List<FoodEntry>>(
                  stream: controller.recentMeals,
                  builder: (context, snapshot) {
                    final recent = snapshot.data ?? [];
                    if (recent.isEmpty) {
                      return const Text(
                        'No recent items',
                        style: TextStyle(
                          color: NishTokens.textMuted,
                          fontSize: 12,
                        ),
                      );
                    }

                    // Distinct by name
                    final distinctRecent = <String, FoodEntry>{};
                    for (var r in recent) {
                      if (!distinctRecent.containsKey(r.itemName)) {
                        distinctRecent[r.itemName] = r;
                      }
                    }

                    return ListView(
                      scrollDirection: Axis.horizontal,
                      children: distinctRecent.values
                          .map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ActionChip(
                                label: Text(r.itemName),
                                onPressed: () => _fillFromRecent(r),
                                backgroundColor: NishTokens.primary.withAlpha(
                                  20,
                                ),
                                labelStyle: const TextStyle(
                                  color: NishTokens.primary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _proteinController,
                    decoration: const InputDecoration(
                      labelText: 'Protein (g)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: NishTokens.textPrimary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _calController,
                    decoration: const InputDecoration(
                      labelText: 'Calories',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: NishTokens.textPrimary),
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
                    decoration: const InputDecoration(
                      labelText: 'Carbs (g)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: NishTokens.textPrimary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _fatController,
                    decoration: const InputDecoration(
                      labelText: 'Fat (g)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: NishTokens.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags (comma separated)',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: NishTokens.textPrimary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: NishTokens.textPrimary),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final name = _nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a food name')),
                  );
                  return;
                }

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
                  SnackBar(
                    content: Text(
                      widget.entry == null ? 'Meal Logged!' : 'Meal Updated!',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: NishTokens.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                widget.entry == null ? 'Save Meal' : 'Update Meal',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
