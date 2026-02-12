import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/features/nutrition/controllers/nutrition_controller.dart';
import 'package:nish/common/utils/date_utils.dart'; 
import 'package:nish/database/app_database.dart';
import 'widgets/nutrition_dashboard.dart';
import 'widgets/food_log_list.dart';
import 'widgets/water_log_list.dart';
import 'widgets/nutrition_charts.dart';
import 'widgets/add_meal_sheet.dart';
import '../routine/routine_screen.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NutritionController(),
      child: const _NutritionView(),
    );
  }
}

class _NutritionView extends StatelessWidget {
  const _NutritionView();

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NutritionController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: 'Routine Plan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RoutineScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              // TODO: Date picker for history
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 80),
        children: [
          // Dashboard (Macros + Quick Add)
          NutritionDashboard(),
          
          const Divider(height: 32),

          // Weekly Charts
          StreamBuilder<List<FoodEntry>>(
            stream: controller.weeklyFood,
            builder: (context, foodSnapshot) {
              return StreamBuilder<List<WaterEntry>>(
                stream: controller.weeklyWater,
                builder: (context, waterSnapshot) {
                  return StreamBuilder<List<DailyCheckin>>(
                    stream: controller.weeklyCheckins,
                    builder: (context, checkinSnapshot) {
                      return NutritionCharts(
                        weeklyFood: foodSnapshot.data ?? [],
                        weeklyWater: waterSnapshot.data ?? [],
                        weeklyCheckins: checkinSnapshot.data ?? [],
                      );
                    },
                  );
                }
              );
            },
          ),
          
          const Divider(height: 32),
          
          // Food Log
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Today\'s Log', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FoodLogList(), // REMOVED CONST
          
          const Divider(height: 32),
          
          // Water Log
          const WaterLogList(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (context) => const AddMealSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
