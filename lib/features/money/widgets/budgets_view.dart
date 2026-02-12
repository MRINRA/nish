import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/money_controller.dart';
import '../../../database/app_database.dart';
import '../../../common/theme/nish_tokens.dart';

class BudgetsView extends StatelessWidget {
  final MoneyController controller;

  const BudgetsView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final categories = controller.categories;
    final spendMap = controller.getSpendByCategory();
    final budgets = controller.monthlyBudgets;

    return Padding(
      padding: const EdgeInsets.all(NishTokens.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Budgets',
            style: TextStyle(
              color: NishTokens.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final spend = spendMap[cat.name] ?? 0.0;
                CategoryBudget? budget;
                try {
                  budget = budgets.firstWhere((b) => b.categoryId == cat.id);
                } catch (_) {
                  budget = null;
                }
                final limit = budget?.limitAmount ?? cat.monthlyLimit ?? 0.0;

                return _BudgetProgressTile(
                  category: cat,
                  spend: spend,
                  limit: limit,
                  onSetLimit: (val) => controller.setBudget(cat.id, val),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetProgressTile extends StatelessWidget {
  final BudgetCategory category;
  final double spend;
  final double limit;
  final Function(double) onSetLimit;

  const _BudgetProgressTile({
    required this.category,
    required this.spend,
    required this.limit,
    required this.onSetLimit,
  });

  @override
  Widget build(BuildContext context) {
    final hasLimit = limit > 0;
    final percent = hasLimit ? (spend / limit).clamp(0.0, 1.0) : 0.0;
    final isOver = hasLimit && spend > limit;
    final color = isOver
        ? NishTokens.expense
        : (hasLimit ? NishTokens.income : NishTokens.info);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: NishTokens.surface,
        borderRadius: NishTokens.borderCircle,
        boxShadow: NishTokens.shadow,
      ),
      child: InkWell(
        onTap: () => _showSetLimitDialog(context),
        borderRadius: NishTokens.borderCircle,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(
                      color: NishTokens.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    hasLimit
                        ? '৳${NumberFormat('#,###').format(spend)} / ৳${NumberFormat('#,###').format(limit)}'
                        : '৳${NumberFormat('#,###').format(spend)} (No limit)',
                    style: TextStyle(
                      color: isOver
                          ? NishTokens.expense
                          : NishTokens.textSecondary,
                      fontWeight: isOver ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              if (hasLimit) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    backgroundColor: NishTokens.border.withAlpha(26),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showSetLimitDialog(BuildContext context) {
    final ctrl = TextEditingController(
      text: limit > 0 ? limit.toInt().toString() : '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NishTokens.surface,
        title: Text(
          'Set Budget for ${category.name}',
          style: const TextStyle(color: NishTokens.textPrimary),
        ),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Monthly Limit',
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
              final val = double.tryParse(ctrl.text);
              if (val != null) {
                onSetLimit(val);
                Navigator.pop(ctx);
              }
            },
            child: const Text(
              'Set',
              style: TextStyle(color: NishTokens.primary),
            ),
          ),
        ],
      ),
    );
  }
}
