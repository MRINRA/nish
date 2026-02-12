import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nish/features/nutrition/controllers/nutrition_controller.dart';
import 'package:nish/database/app_database.dart';
import 'package:intl/intl.dart';

class WaterLogList extends StatelessWidget {
  const WaterLogList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NutritionController>(context);

    return StreamBuilder<List<WaterEntry>>(
      stream: controller.dailyWaterEntries,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final entries = snapshot.data!;

        if (entries.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Text(
                'Water History',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return ListTile(
                  leading: const Icon(
                    Icons.water_drop,
                    color: Colors.cyanAccent,
                  ),
                  title: Text('${entry.ml} ml'),
                  subtitle: Text(DateFormat('hh:mm a').format(entry.entryTime)),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Colors.grey,
                    ),
                    onPressed: () => controller.deleteWater(entry.id),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
