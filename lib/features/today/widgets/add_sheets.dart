import 'package:flutter/material.dart';
import '../controllers/today_controller.dart';
import 'package:nish/common/theme/app_colors.dart';
import '../../../common/mixins/action_handler.dart';

// ── ADD MEAL SHEET ──
void showAddMealSheet(BuildContext context, TodayController controller) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => _AddMealForm(controller: controller),
  );
}

class _AddMealForm extends StatefulWidget {
  final TodayController controller;
  const _AddMealForm({required this.controller});

  @override
  State<_AddMealForm> createState() => _AddMealFormState();
}

class _AddMealFormState extends State<_AddMealForm> with ActionHandler {
  final _nameCtrl = TextEditingController();
  final _calsCtrl = TextEditingController();
  final _protCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add Meal', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Food Name (e.g. Eggs)',
            ),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _calsCtrl,
                  decoration: const InputDecoration(labelText: 'Calories'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _protCtrl,
                  decoration: const InputDecoration(labelText: 'Protein (g)'),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              return ElevatedButton(
                onPressed: widget.controller.isSaving
                    ? null
                    : () async {
                        final name = _nameCtrl.text;
                        if (name.isEmpty) return;

                        await handleAction(
                          context: context,
                          action: () => widget.controller.addMeal(
                            name,
                            double.tryParse(_calsCtrl.text) ?? 0,
                            double.tryParse(_protCtrl.text) ?? 0,
                          ),
                          successMessage: 'Meal added!',
                          onSuccess: () => Navigator.pop(context),
                        );
                      },
                child: widget.controller.isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Add Meal'),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── ADD WATER SHEET ──
void showAddWaterSheet(BuildContext context, TodayController controller) {
  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Add Water', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _WaterButton(ml: 250, controller: controller),
              _WaterButton(ml: 500, controller: controller),
              _WaterButton(ml: 750, controller: controller),
            ],
          ),
        ],
      ),
    ),
  );
}

class _WaterButton extends StatelessWidget with ActionHandler {
  final int ml;
  final TodayController controller;

  const _WaterButton({required this.ml, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isBusy = controller.isSaving;
        return InkWell(
          onTap: isBusy
              ? null
              : () async {
                  await handleAction(
                    context: context,
                    action: () => controller.addWater(ml),
                    successMessage: 'Added ${ml}ml water!',
                    onSuccess: () => Navigator.pop(context),
                  );
                },
          child: Opacity(
            opacity: isBusy ? 0.5 : 1.0,
            child: Column(
              children: [
                Icon(Icons.local_drink, size: 40, color: AppColors.waterColor),
                const SizedBox(height: 8),
                Text('+${ml}ml'),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── ADD EXPENSE SHEET ──
void showAddExpenseSheet(BuildContext context, TodayController controller) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => _AddExpenseForm(controller: controller),
  );
}

class _AddExpenseForm extends StatefulWidget {
  final TodayController controller;
  const _AddExpenseForm({required this.controller});

  @override
  State<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends State<_AddExpenseForm> with ActionHandler {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _category = 'Food';

  final List<String> _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add Expense', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            decoration: const InputDecoration(
              labelText: 'Amount (BDT)',
              prefixText: '৳ ',
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            items: _categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
            decoration: const InputDecoration(labelText: 'Category'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(labelText: 'Note (Optional)'),
          ),
          const SizedBox(height: 24),
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.expenseColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: widget.controller.isSaving
                    ? null
                    : () async {
                        final amount = double.tryParse(_amountCtrl.text);
                        if (amount == null) return;

                        await handleAction(
                          context: context,
                          action: () => widget.controller.addExpense(
                            amount,
                            _category,
                            _noteCtrl.text,
                          ),
                          successMessage: 'Expense added!',
                          onSuccess: () => Navigator.pop(context),
                        );
                      },
                child: widget.controller.isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Add Expense'),
              );
            },
          ),
        ],
      ),
    );
  }
}
