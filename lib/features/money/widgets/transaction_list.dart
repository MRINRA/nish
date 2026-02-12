import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../database/app_database.dart';
import '../../../common/theme/nish_tokens.dart';

class TransactionList extends StatelessWidget {
  final List<MoneyTransaction> transactions;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  final Function(int)? onDelete;

  const TransactionList({
    super.key,
    required this.transactions,
    this.shrinkWrap = false,
    this.physics,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text(
            'No transactions found.',
            style: TextStyle(color: NishTokens.textMuted),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: transactions.length,
      padding: const EdgeInsets.symmetric(vertical: 8),
      separatorBuilder: (context, index) => Divider(
        height: 1,
        color: NishTokens.border.withAlpha(26),
        indent: 16,
        endIndent: 16,
      ),
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final isExpense = tx.type == 'expense';
        final color = isExpense ? NishTokens.expense : NishTokens.income;

        return Dismissible(
          key: Key('tx_${tx.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: NishTokens.expense,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: NishTokens.surface,
                title: const Text(
                  'Delete Transaction',
                  style: TextStyle(color: NishTokens.textPrimary),
                ),
                content: const Text(
                  'Are you sure you want to delete this transaction?',
                  style: TextStyle(color: NishTokens.textSecondary),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: NishTokens.expense),
                    ),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) {
            onDelete?.call(tx.id);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isExpense ? Icons.remove : Icons.add,
                  color: color,
                  size: 18,
                ),
              ),
              title: Text(
                tx.category,
                style: const TextStyle(
                  color: NishTokens.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              subtitle: Text(
                '${DateFormat('MMM d, h:mm a').format(tx.entryTime)}${tx.note != null && tx.note!.isNotEmpty ? ' • ${tx.note}' : ''}',
                style: const TextStyle(
                  color: NishTokens.textMuted,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Text(
                '${isExpense ? '-' : '+'}৳${NumberFormat('#,###').format(tx.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
