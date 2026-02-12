import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/money_controller.dart';
import '../../../database/app_database.dart';
import '../../../common/theme/nish_tokens.dart';
import 'transaction_list.dart';

class MoneyCalendar extends StatefulWidget {
  final MoneyController controller;

  const MoneyCalendar({super.key, required this.controller});

  @override
  State<MoneyCalendar> createState() => _MoneyCalendarState();
}

class _MoneyCalendarState extends State<MoneyCalendar> {
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.controller.selectedMonth;
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(
      widget.controller.selectedMonth.year,
      widget.controller.selectedMonth.month,
    );
    final firstDayOffset =
        DateTime(
          widget.controller.selectedMonth.year,
          widget.controller.selectedMonth.month,
          1,
        ).weekday %
        7;

    // Group transactions by day
    final Map<int, List<MoneyTransaction>> dayMap = {};
    for (final tx in widget.controller.monthTransactions) {
      dayMap[tx.entryTime.day] ??= [];
      dayMap[tx.entryTime.day]!.add(tx);
    }

    return Column(
      children: [
        // Calendar Grid
        _buildCalendarGrid(daysInMonth, firstDayOffset, dayMap),

        const Divider(color: NishTokens.border, height: 1),

        // Selected Day Details
        if (_selectedDay != null)
          Expanded(
            child: _DayDetails(
              date: _selectedDay!,
              transactions: dayMap[_selectedDay!.day] ?? [],
              onDelete: widget.controller.deleteTransaction,
            ),
          )
        else
          const Expanded(
            child: Center(
              child: Text(
                'Select a day to see transactions',
                style: TextStyle(color: NishTokens.textMuted),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCalendarGrid(
    int daysInMonth,
    int offset,
    Map<int, List<MoneyTransaction>> dayMap,
  ) {
    final weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdays
                .map(
                  (d) => SizedBox(
                    width: 40,
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: NishTokens.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: daysInMonth + offset,
            itemBuilder: (context, index) {
              if (index < offset) return const SizedBox.shrink();

              final day = index - offset + 1;
              final hasTransactions = dayMap.containsKey(day);
              final isSelected = _selectedDay?.day == day;
              final today = DateTime.now();
              final isToday =
                  today.day == day &&
                  today.month == widget.controller.selectedMonth.month &&
                  today.year == widget.controller.selectedMonth.year;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDay = DateTime(
                      widget.controller.selectedMonth.year,
                      widget.controller.selectedMonth.month,
                      day,
                    );
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? NishTokens.primary.withAlpha(51) : null,
                    borderRadius: BorderRadius.circular(12),
                    border: isToday
                        ? Border.all(color: NishTokens.primary, width: 2)
                        : (isSelected
                              ? Border.all(
                                  color: NishTokens.primary.withAlpha(128),
                                )
                              : null),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontWeight: isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected || isToday
                              ? NishTokens.textPrimary
                              : NishTokens.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      if (hasTransactions)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: NishTokens.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayDetails extends StatelessWidget {
  final DateTime date;
  final List<MoneyTransaction> transactions;
  final Future<void> Function(int) onDelete;

  const _DayDetails({
    required this.date,
    required this.transactions,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final income = transactions
        .where((t) => t.type == 'income')
        .fold(0.0, (s, t) => s + t.amount);
    final expense = transactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (s, t) => s + t.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('EEEE, MMM d').format(date),
                style: const TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  if (income > 0)
                    Text(
                      '+৳${NumberFormat('#,###').format(income)}',
                      style: const TextStyle(
                        color: NishTokens.income,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  if (income > 0 && expense > 0) const Text('  '),
                  if (expense > 0)
                    Text(
                      '-৳${NumberFormat('#,###').format(expense)}',
                      style: const TextStyle(
                        color: NishTokens.expense,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: transactions.isEmpty
              ? const Center(
                  child: Text(
                    'No transactions for this day.',
                    style: TextStyle(color: NishTokens.textMuted),
                  ),
                )
              : TransactionList(transactions: transactions),
        ),
      ],
    );
  }
}
