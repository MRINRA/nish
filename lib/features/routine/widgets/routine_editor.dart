import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/routine_controller.dart';
import '../../../database/app_database.dart';
import '../../../common/theme/nish_tokens.dart';

class RoutineEditor extends StatelessWidget {
  const RoutineEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<RoutineController>(context);

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final items = controller.items;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: NishTokens.primary,
        onPressed: () => _showItemDialog(context, controller, null),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'No routine items. Tap + to add.',
                style: TextStyle(color: NishTokens.textSecondary),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              onReorder: (oldIndex, newIndex) {
                // Future: Implementation for reordering if needed
              },
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  key: ValueKey(item.id),
                  color: NishTokens.surface,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    title: Text(
                      item.title,
                      style: const TextStyle(color: NishTokens.textPrimary),
                    ),
                    subtitle: item.subtitle != null
                        ? Text(
                            item.subtitle!,
                            style: const TextStyle(color: NishTokens.textMuted),
                          )
                        : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: NishTokens.primary,
                          ),
                          onPressed: () =>
                              _showItemDialog(context, controller, item),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () =>
                              _confirmDelete(context, controller, item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showItemDialog(
    BuildContext context,
    RoutineController controller,
    RoutineItem? item,
  ) {
    final titleController = TextEditingController(text: item?.title);
    final subtitleController = TextEditingController(text: item?.subtitle);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NishTokens.surface,
        title: Text(
          item == null ? 'Add Routine Item' : 'Edit Routine Item',
          style: const TextStyle(color: NishTokens.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: NishTokens.textPrimary),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subtitleController,
              decoration: const InputDecoration(
                labelText: 'Subtitle / Notes (Optional)',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: NishTokens.textPrimary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: NishTokens.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              if (item == null) {
                controller.addItem(title, subtitleController.text.trim());
              } else {
                controller.updateItem(
                  item.id,
                  title,
                  subtitleController.text.trim(),
                );
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NishTokens.primary,
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    RoutineController controller,
    RoutineItem item,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NishTokens.surface,
        title: const Text(
          'Delete Entry?',
          style: TextStyle(color: NishTokens.textPrimary),
        ),
        content: Text(
          'Remove "${item.title}" from your daily routine template?',
          style: const TextStyle(color: NishTokens.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteItem(item.id);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}
