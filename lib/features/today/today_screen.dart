import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/today_controller.dart';
import 'widgets/today_summary_row.dart';
import 'widgets/daily_score_card.dart';
import 'widgets/routine_checklist.dart';
import 'widgets/quick_action_grid.dart';
import 'widgets/add_sheets.dart';
import 'widgets/debug_panel.dart';
import '../../common/utils/date_utils.dart';
import '../../../common/mixins/action_handler.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Provide the controller here (scoped to this screen subtree).
    // Note: If this screen is kept alive by IndexedStack, the controller persists.
    return ChangeNotifierProvider(
      create: (_) => TodayController()..loadData(),
      child: const _TodayView(),
    );
  }
}

class _TodayView extends StatelessWidget with ActionHandler {
  const _TodayView();

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<TodayController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Today',
            onPressed: () => _confirmReset(context, controller),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            const SizedBox(height: 16),
            // Date Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GestureDetector(
                onLongPress: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DebugPanel()),
                  );
                },
                child: Text(
                  AppDateUtils.fullDate(DateTime.now()),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
            ),
            
            // Score Card
            DailyScoreCard(
              score: controller.dailyScore,
              isLoading: controller.isLoading,
            ),
            
            // Summary Row (New)
            TodaySummaryRow(
              mealsCount: controller.todayFoodCount,
              waterMl: controller.todayWaterMl,
              expenseTotal: controller.todayExpenseTotal,
              isWorkoutDone: controller.checkin?.workoutDone ?? false,
            ),

            // Quick Actions
            QuickActionGrid(
              isWorkoutDone: controller.checkin?.workoutDone ?? false,
              onAddMeal: () => showAddMealSheet(context, controller),
              onAddWater: () => showAddWaterSheet(context, controller),
              onWorkoutToggle: () async {
                await handleAction(
                  context: context,
                  action: () => controller.toggleWorkout(),
                  successMessage: 'Workout status updated!',
                );
              },
              onAddExpense: () => showAddExpenseSheet(context, controller),
            ),

            const SizedBox(height: 24),
            const Divider(),
            
            // Routine
            const RoutineChecklist(),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, TodayController controller) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Today?'),
        content: const Text(
          'This will clear all meals, water, and expenses logged for today.\n\nHistorical data is safe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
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
}
