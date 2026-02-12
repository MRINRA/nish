import 'package:flutter/material.dart';
import '../controllers/money_controller.dart';
import '../../../database/app_database.dart';
import '../../../common/theme/nish_tokens.dart';

class ManageCategoriesWalletsScreen extends StatelessWidget {
  final MoneyController controller;

  const ManageCategoriesWalletsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NishTokens.background,
      appBar: AppBar(
        title: const Text('Categories & Wallets'),
        backgroundColor: NishTokens.surface,
        foregroundColor: NishTokens.textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          _SectionHeader(
            title: 'Categories',
            onAdd: () => _addCategory(context),
          ),
          ...controller.categories.map(
            (c) => ListTile(
              title: Text(
                c.name,
                style: const TextStyle(color: NishTokens.textPrimary),
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: NishTokens.expense,
                ),
                onPressed: () => _deleteCategory(context, c),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: NishTokens.border, height: 1),
          ),
          _SectionHeader(title: 'Wallets', onAdd: () => _addWallet(context)),
          ...controller.wallets.map(
            (w) => ListTile(
              title: Text(
                w.name,
                style: const TextStyle(color: NishTokens.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addCategory(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Category'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                controller.addCategory(ctrl.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addWallet(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Wallet'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                controller.addWallet(ctrl.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _deleteCategory(BuildContext context, BudgetCategory category) {
    // Check if used
    final isUsed = controller.monthTransactions.any(
      (t) => t.category == category.name,
    );

    if (isUsed) {
      String? reassignTo;
      showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Category in Use'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('This category has transactions. Reassign them to:'),
                DropdownButton<String>(
                  value: reassignTo,
                  items: controller.categories
                      .where((c) => c.id != category.id)
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.name,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => reassignTo = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: reassignTo == null
                    ? null
                    : () {
                        controller.deleteCategory(
                          category.id,
                          reassignTo: reassignTo,
                        );
                        Navigator.pop(ctx);
                      },
                child: const Text(
                  'Reassign & Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      controller.deleteCategory(category.id);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onAdd;
  const _SectionHeader({required this.title, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: NishTokens.textPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.add_circle_outline, color: NishTokens.primary),
        onPressed: onAdd,
      ),
    );
  }
}
