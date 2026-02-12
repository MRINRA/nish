import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../common/theme/nish_tokens.dart';

class MoneySpendChart extends StatelessWidget {
  final Map<String, double> spendByCategory;
  final VoidCallback? onViewAll;

  const MoneySpendChart({
    super.key,
    required this.spendByCategory,
    this.onViewAll,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Spend by Category',
                style: TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (spendByCategory.isNotEmpty)
                GestureDetector(
                  onTap: onViewAll,
                  child: const Text(
                    'View all',
                    style: TextStyle(
                      color: NishTokens.info,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (spendByCategory.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  'No expenses this month',
                  style: TextStyle(color: NishTokens.textMuted),
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 50,
                  sections: _getSections(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildLegend(),
          ],
        ],
      ),
    );
  }

  List<PieChartSectionData> _getSections() {
    final data = spendByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      
      return PieChartSectionData(
        color: _getColor(index),
        value: item.value,
        title: '', // Don't show labels on donut for premium look
        radius: 20,
      );
    }).toList();
  }

  Widget _buildLegend() {
    final sortedData = spendByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final top3 = sortedData.take(3).toList();

    return Column(
      children: top3.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final total = spendByCategory.values.fold(0.0, (sum, v) => sum + v);
        final percentage = (item.value / total * 100).toStringAsFixed(1);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _getColor(index),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.key,
                  style: const TextStyle(
                    color: NishTokens.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '৳${NumberFormat('#,###').format(item.value)} ($percentage%)',
                style: const TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getColor(int index) {
    const colors = [
      NishTokens.primary,
      Color(0xFFFFA726),
      Color(0xFF66BB6A),
      Color(0xFF26C6DA),
      Color(0xFF5C6BC0),
      Color(0xFFAB47BC),
      Color(0xFFEC407A),
    ];
    return colors[index % colors.length];
  }
}
