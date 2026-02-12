import 'package:flutter/material.dart';
import '../controllers/money_controller.dart';
import '../../../database/app_database.dart';
import '../../../common/theme/nish_tokens.dart';
import '../utils/savings_logic.dart';
import 'package:intl/intl.dart';

class SavingsGoalsView extends StatelessWidget {
  final MoneyController controller;

  const SavingsGoalsView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final goals = controller.savingsGoals;

    return Padding(
      padding: const EdgeInsets.all(NishTokens.padding),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Savings Goals',
                style: TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => _showAddGoalDialog(context),
                icon: const Icon(Icons.add_task, color: NishTokens.primary),
                tooltip: 'New Savings Goal',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: goals.isEmpty
                ? const Center(
                    child: Text(
                      'No savings goals yet.',
                      style: TextStyle(color: NishTokens.textMuted),
                    ),
                  )
                : ListView.builder(
                    itemCount: goals.length,
                    itemBuilder: (context, index) {
                      final goal = goals[index];
                      return SavingsGoalCard(
                        goal: goal,
                        onDeposit: () => _showAmountDialog(context, goal, true),
                        onWithdraw: () =>
                            _showAmountDialog(context, goal, false),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: NishTokens.surface,
          title: const Text(
            'New Savings Goal',
            style: TextStyle(color: NishTokens.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                style: const TextStyle(color: NishTokens.textPrimary),
              ),
              TextField(
                controller: targetCtrl,
                decoration: const InputDecoration(labelText: 'Target Amount'),
                keyboardType: TextInputType.number,
                style: const TextStyle(color: NishTokens.textPrimary),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  selectedDate == null
                      ? 'Target Date (Optional)'
                      : DateFormat('MMM d, yyyy').format(selectedDate!),
                  style: TextStyle(
                    color: selectedDate == null
                        ? NishTokens.textMuted
                        : NishTokens.textPrimary,
                  ),
                ),
                trailing: const Icon(
                  Icons.calendar_today,
                  color: NishTokens.primary,
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setState(() => selectedDate = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final target = double.tryParse(targetCtrl.text);
                if (titleCtrl.text.isNotEmpty && target != null) {
                  controller.addSavingsGoal(
                    titleCtrl.text,
                    target,
                    selectedDate,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text(
                'Create',
                style: TextStyle(color: NishTokens.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAmountDialog(
    BuildContext context,
    SavingsGoal goal,
    bool isDeposit,
  ) {
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NishTokens.surface,
        title: Text(
          isDeposit
              ? 'Deposit to ${goal.title}'
              : 'Withdraw from ${goal.title}',
          style: const TextStyle(color: NishTokens.textPrimary),
        ),
        content: TextField(
          controller: amountCtrl,
          decoration: const InputDecoration(
            labelText: 'Amount',
            prefixText: '৳ ',
          ),
          keyboardType: TextInputType.number,
          autofocus: true,
          style: const TextStyle(color: NishTokens.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text);
              if (amount != null && amount > 0) {
                controller.adjustGoal(goal.id, isDeposit ? amount : -amount);
                Navigator.pop(ctx);
              }
            },
            child: Text(
              isDeposit ? 'Deposit' : 'Withdraw',
              style: TextStyle(
                color: isDeposit ? NishTokens.income : NishTokens.expense,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SavingsGoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;

  const SavingsGoalCard({
    super.key,
    required this.goal,
    required this.onDeposit,
    required this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    final percent = SavingsLogic.getProgress(
      goal.targetAmount,
      goal.currentAmount,
    );
    final remaining = SavingsLogic.getRemaining(
      goal.targetAmount,
      goal.currentAmount,
    );
    final daysLeft = SavingsLogic.getDaysLeft(goal.targetDate);
    final dailyNeeded = SavingsLogic.getDailyNeeded(
      goal.targetAmount,
      goal.currentAmount,
      goal.targetDate,
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: NishTokens.surface,
        borderRadius: NishTokens.borderCircle,
        boxShadow: NishTokens.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                goal.title,
                style: const TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '৳${goal.targetAmount.toInt()}',
                style: const TextStyle(
                  color: NishTokens.info,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: NishTokens.border.withAlpha(26),
              valueColor: AlwaysStoppedAnimation<Color>(
                percent >= 1.0 ? NishTokens.income : NishTokens.info,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Saved: ৳${goal.currentAmount.toInt()}',
                style: const TextStyle(
                  color: NishTokens.textSecondary,
                  fontSize: 12,
                ),
              ),
              Text(
                '${(percent * 100).toInt()}%',
                style: const TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (remaining > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Remaining: ৳${NumberFormat('#,###').format(remaining)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: NishTokens.textMuted,
                  ),
                ),
                if (goal.targetDate != null)
                  Text(
                    '$daysLeft days left',
                    style: const TextStyle(
                      fontSize: 12,
                      color: NishTokens.textMuted,
                    ),
                  ),
              ],
            ),
            if (dailyNeeded > 0) ...[
              const SizedBox(height: 4),
              Text(
                'Save ৳${dailyNeeded.toStringAsFixed(0)} / day to reach goal',
                style: const TextStyle(
                  fontSize: 12,
                  color: NishTokens.income,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onWithdraw,
                  icon: const Icon(Icons.remove, size: 16),
                  label: const Text('Withdraw'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: NishTokens.textSecondary,
                    side: const BorderSide(color: NishTokens.border),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onDeposit,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Deposit'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NishTokens.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
