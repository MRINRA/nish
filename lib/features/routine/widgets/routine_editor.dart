import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/features/routine/controllers/routine_controller.dart';
import 'package:nish/features/today/repositories/routine_repository.dart'; 
import 'package:nish/database/app_database.dart'; // For RoutineItem

class RoutineEditor extends StatelessWidget {
  const RoutineEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<RoutineController>(context);

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final items = controller.items;

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No routine items found.'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Trigger reload/import manually if needed
                // Controller loadItems logic handles it.
              },
              child: const Text('Reload Defaults'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
       floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showItemDialog(context, controller, null);
        },
        child: const Icon(Icons.add),
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: items.length,
        onReorder: (oldIndex, newIndex) {
          // TODO: Implement reorder in controller/repo
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reordering not implemented yet')));
        },
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            key: ValueKey(item.id),
            title: Text(item.title),
            subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showItemDialog(context, controller, item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _confirmDelete(context, controller, item),
                ),
                const Icon(Icons.drag_handle),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showItemDialog(BuildContext context, RoutineController controller, RoutineItem? item) {
    final titleController = TextEditingController(text: item?.title);
    final subtitleController = TextEditingController(text: item?.subtitle);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Add Item' : 'Edit Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              autofocus: true,
            ),
            TextField(
              controller: subtitleController,
              decoration: const InputDecoration(labelText: 'Subtitle (Optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              
              if (item == null) {
                controller.addItem(title, subtitleController.text.trim());
              } else {
                controller.updateItem(item.id, title, subtitleController.text.trim());
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, RoutineController controller, RoutineItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item?'),
        content: Text('Delete "${item.title}"?'),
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
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
