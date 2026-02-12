import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/today_controller.dart';

class RoutineChecklist extends StatelessWidget {
  const RoutineChecklist({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodayController>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final items = controller.routineItems;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Text(
                'Today\'s Routine',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isChecked = controller.completedRoutineIds.contains(
                  item.id,
                );

                return CheckboxListTile(
                  title: Text(
                    item.title,
                    style: TextStyle(
                      decoration: isChecked ? TextDecoration.lineThrough : null,
                      color: isChecked ? Theme.of(context).disabledColor : null,
                    ),
                  ),
                  subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
                  value: isChecked,
                  onChanged: (val) {
                    controller.toggleRoutineItem(item.id);
                  },
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
