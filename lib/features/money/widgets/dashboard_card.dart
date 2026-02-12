import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../common/theme/nish_tokens.dart';

class DashboardCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const DashboardCard({
    super.key,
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
