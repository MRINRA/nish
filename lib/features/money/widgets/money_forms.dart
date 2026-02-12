import 'package:flutter/material.dart';
import '../controllers/money_controller.dart';
import '../../../common/mixins/action_handler.dart';
import '../../../common/theme/nish_tokens.dart';

void showAddTransactionSheet(BuildContext context, MoneyController controller) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AddTransactionForm(controller: controller),
  );
}

class _AddTransactionForm extends StatefulWidget {
  final MoneyController controller;
  const _AddTransactionForm({required this.controller});

  @override
  State<_AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<_AddTransactionForm>
    with ActionHandler {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _type = 'expense';
  String? _category;
  String? _wallet = 'Cash';

  @override
  void initState() {
    super.initState();
    if (widget.controller.categories.isNotEmpty) {
      _category = widget.controller.categories.first.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      decoration: const BoxDecoration(
        color: NishTokens.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Add Transaction',
                style: TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: NishTokens.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 16),

          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'income',
                label: Text('Income'),
                icon: Icon(Icons.add_circle_outline),
              ),
              ButtonSegment(
                value: 'expense',
                label: Text('Expense'),
                icon: Icon(Icons.remove_circle_outline),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (v) => setState(() => _type = v.first),
            style: SegmentedButton.styleFrom(
              backgroundColor: NishTokens.background,
              foregroundColor: NishTokens.textSecondary,
              selectedBackgroundColor: NishTokens.primary,
              selectedForegroundColor: Colors.white,
            ),
          ),

          const SizedBox(height: 24),
          TextField(
            controller: _amountCtrl,
            style: const TextStyle(color: NishTokens.textPrimary, fontSize: 18),
            decoration: InputDecoration(
              labelText: 'Amount (BDT)',
              labelStyle: const TextStyle(color: NishTokens.textSecondary),
              prefixText: '৳ ',
              prefixStyle: const TextStyle(
                color: NishTokens.primary,
                fontWeight: FontWeight.bold,
              ),
              filled: true,
              fillColor: NishTokens.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
          ),

          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _category,
            dropdownColor: NishTokens.surface,
            style: const TextStyle(color: NishTokens.textPrimary),
            items: widget.controller.categories
                .map(
                  (c) => DropdownMenuItem(value: c.name, child: Text(c.name)),
                )
                .toList(),
            onChanged: (v) => setState(() => _category = v),
            decoration: InputDecoration(
              labelText: 'Category',
              labelStyle: const TextStyle(color: NishTokens.textSecondary),
              filled: true,
              fillColor: NishTokens.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _wallet,
            dropdownColor: NishTokens.surface,
            style: const TextStyle(color: NishTokens.textPrimary),
            items: widget.controller.wallets
                .map(
                  (w) => DropdownMenuItem(value: w.name, child: Text(w.name)),
                )
                .toList(),
            onChanged: (v) => setState(() => _wallet = v),
            decoration: InputDecoration(
              labelText: 'Wallet',
              labelStyle: const TextStyle(color: NishTokens.textSecondary),
              filled: true,
              fillColor: NishTokens.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 16),
          TextField(
            controller: _noteCtrl,
            style: const TextStyle(color: NishTokens.textPrimary),
            decoration: InputDecoration(
              labelText: 'Note (Optional)',
              labelStyle: const TextStyle(color: NishTokens.textSecondary),
              filled: true,
              fillColor: NishTokens.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 32),
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              return ElevatedButton(
                onPressed: widget.controller.isSaving
                    ? null
                    : () => _submit(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NishTokens.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: widget.controller.isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Transaction',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _submit(BuildContext context) {
    if (widget.controller.isSaving) return;
    final amountText = _amountCtrl.text.trim();
    if (amountText.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter an amount')));
      return;
    }
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount > 0')),
      );
      return;
    }
    if (_category == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    handleAction(
      context: context,
      action: () => widget.controller.addTransaction(
        amount: amount,
        type: _type,
        category: _category!,
        wallet: _wallet,
        note: _noteCtrl.text.isEmpty ? null : _noteCtrl.text,
      ),
      successMessage: 'Transaction saved!',
      onSuccess: () => Navigator.pop(context),
    );
  }
}
