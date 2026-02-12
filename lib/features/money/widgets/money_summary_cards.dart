import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../common/theme/nish_tokens.dart';

class MoneySummaryCards extends StatelessWidget {
  final double income;
  final double expense;
  final double net;

  const MoneySummaryCards({
    super.key,
    required this.income,
    required this.expense,
    required this.net,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryRowCard(
                label: 'Income',
                amount: income,
                color: NishTokens.income,
                icon: Icons.add_circle_outline,
              ),
            ),
            const SizedBox(width: NishTokens.spacingMd),
            Expanded(
              child: _SummaryRowCard(
                label: 'Expense',
                amount: expense,
                color: NishTokens.expense,
                icon: Icons.remove_circle_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: NishTokens.spacingMd),
        _FullWidthSummaryCard(
          label: 'Net Balance',
          amount: net,
          color: net >= 0 ? NishTokens.income : NishTokens.expense,
          icon: Icons.account_balance_wallet_outlined,
        ),
      ],
    );
  }
}

class _SummaryRowCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _SummaryRowCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(NishTokens.padding),
      decoration: BoxDecoration(
        color: NishTokens.surface,
        borderRadius: NishTokens.borderCircle,
        border: Border(
          top: BorderSide(color: color, width: 3),
        ),
        boxShadow: NishTokens.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color.withAlpha(179), size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: NishTokens.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '৳${NumberFormat('#,##,###').format(amount)}',
            style: const TextStyle(
              color: NishTokens.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _FullWidthSummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _FullWidthSummaryCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(NishTokens.padding),
      decoration: BoxDecoration(
        color: NishTokens.surface,
        borderRadius: NishTokens.borderCircle,
        boxShadow: NishTokens.shadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: NishTokens.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '৳${NumberFormat('#,##,###').format(amount)}',
                style: const TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
