import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/today_controller.dart';
import '../../../common/services/log_service.dart';
import '../../../common/mixins/action_handler.dart';
import '../../../database/app_database.dart';

class DebugPanel extends StatelessWidget with ActionHandler {
  const DebugPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<TodayController>(context);
    final logService = Provider.of<AppLogService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: logService.clear,
            tooltip: 'Clear Logs',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(title: 'Live Totals'),
          _DebugTile(
            label: 'Meals logged',
            value: '${controller.todayFoodCount}',
          ),
          _DebugTile(label: 'Water ml', value: '${controller.todayWaterMl} ml'),
          _DebugTile(
            label: 'Expense BDT',
            value: '৳${controller.todayExpenseTotal}',
          ),
          _DebugTile(
            label: 'Workout',
            value: controller.checkin?.workoutDone == true ? 'DONE' : 'PENDING',
          ),

          const Divider(height: 32),
          _SectionHeader(title: 'Actions'),
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.dataset),
                label: const Text('Seed Demo'),
                onPressed: () => _seedDemoData(context, controller),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Today'),
                onPressed: () => _resetToday(context, controller),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.dangerous),
                label: const Text('Clear All'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade900,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _clearAllData(context),
              ),
            ],
          ),

          const Divider(height: 32),
          _SectionHeader(title: 'DB Write Logs (Last 50)'),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(8),
            ),
            child: logService.logs.isEmpty
                ? const Center(child: Text('No logs yet'))
                : ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: logService.logs.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final log = logService.logs[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${log.timestamp.hour}:${log.timestamp.minute}:${log.timestamp.second} [${log.type}]',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              log.message,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _seedDemoData(
    BuildContext context,
    TodayController controller,
  ) async {
    await handleAction(
      context: context,
      action: () async {
        await controller.addMeal('Demo Breakfast', 450, 25);
        await controller.addWater(500);
        await controller.addExpense(150, 'Food', 'Demo seed');
        if (controller.checkin?.workoutDone == false) {
          await controller.toggleWorkout();
        }
      },
      successMessage: 'Demo data seeded for today!',
    );
  }

  Future<void> _resetToday(
    BuildContext context,
    TodayController controller,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Today?'),
        content: const Text('Delete today\'s meals, water, and expenses?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await handleAction(
        context: context,
        action: () => controller.resetToday(),
        successMessage: 'Today has been reset.',
      );
    }
  }

  Future<void> _clearAllData(BuildContext context) async {
    final TextEditingController textCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('CLEAR ALL DATA?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('This is irreversible. Type "DELETE" to confirm.'),
            const SizedBox(height: 16),
            TextField(
              controller: textCtrl,
              decoration: const InputDecoration(hintText: 'DELETE'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, textCtrl.text == 'DELETE'),
            child: const Text(
              'DESTROY ALL',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await handleAction(
        context: context,
        action: () async {
          final db = AppDatabase.instance;
          // Destructive but ordered.
          // Drift transaction for clearing everything.
          await db.transaction(() async {
            await db.delete(db.foodEntries).go();
            await db.delete(db.waterEntries).go();
            await db.delete(db.moneyTransactions).go();
            await db.delete(db.dailyCheckins).go();
            await db.delete(db.userProfiles).go();
            await db.delete(db.routineItems).go();
            // etc...
          });
          AppLogService().log('SYSTEM', 'ALL DATA CLEARED');
        },
        successMessage: 'All data has been cleared. Restart app recommended.',
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }
}

class _DebugTile extends StatelessWidget {
  final String label;
  final String value;
  const _DebugTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
