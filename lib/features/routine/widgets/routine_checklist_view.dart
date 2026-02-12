import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/routine_controller.dart';
import '../../../common/theme/nish_tokens.dart';

class RoutineChecklistView extends StatelessWidget {
  const RoutineChecklistView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<RoutineController>(context);

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final items = controller.items;
    final completed = controller.completedIds;

    if (items.isEmpty) {
      return const Center(
        child: Text(
          'No routine items. Go to Editor to add them.',
          style: TextStyle(color: NishTokens.textSecondary),
        ),
      );
    }

    final progress = items.isEmpty ? 0.0 : (completed.length / items.length);

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: NishTokens.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: NishTokens.shadow,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Daily Adherence',
                    style: TextStyle(
                      color: NishTokens.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: NishTokens.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: NishTokens.primary.withAlpha(20),
                color: NishTokens.primary,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(
                '${completed.length} of ${items.length} items completed',
                style: const TextStyle(
                  color: NishTokens.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final isDone = completed.contains(item.id);

              return InkWell(
                onTap: () => controller.toggleItem(item.id),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDone
                        ? NishTokens.primary.withAlpha(10)
                        : NishTokens.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDone
                          ? NishTokens.primary.withAlpha(30)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isDone
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isDone
                            ? NishTokens.primary
                            : NishTokens.textMuted,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                color: isDone
                                    ? NishTokens.textPrimary
                                    : NishTokens.textSecondary,
                                fontWeight: isDone
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            if (item.subtitle != null)
                              Text(
                                item.subtitle!,
                                style: TextStyle(
                                  color: NishTokens.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
