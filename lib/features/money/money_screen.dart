import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';
import '../../common/theme/nish_tokens.dart';
import 'controllers/money_controller.dart';
import 'widgets/money_summary_cards.dart';
import 'widgets/money_charts.dart';
import 'widgets/transaction_list.dart';
import 'widgets/calendar_view.dart';
import 'widgets/money_forms.dart';
import '../settings/settings_screen.dart';

import 'widgets/budgets_view.dart';
import 'widgets/savings_goals_view.dart';
import 'widgets/dashboard_card.dart';

class MoneyScreen extends StatefulWidget {
  const MoneyScreen({super.key});

  @override
  State<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends State<MoneyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MoneyController(),
      child: Consumer<MoneyController>(
        builder: (context, controller, _) {
          return Scaffold(
            backgroundColor: NishTokens.background,
            body: SafeArea(
              child: Column(
                children: [
                  // 1. Header Section
                  _MoneyAppBar(
                    onSettingsTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                    onInsightsTap: () {
                      // Placeholder for insights
                    },
                  ),
                  _MonthRow(
                    selectedMonth: controller.selectedMonth,
                    onMonthChanged: controller.setMonth,
                  ),
                  const SizedBox(height: 16),
                  _PillTabBar(tabController: _tabController),
                  const SizedBox(height: 12),

                  // 2. Scrollable Content
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _DashboardView(controller: controller),
                        _CalendarViewContainer(controller: controller),
                        _TransactionsListView(controller: controller),
                        BudgetsView(controller: controller),
                        SavingsGoalsView(controller: controller),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => showAddTransactionSheet(context, controller),
              backgroundColor: NishTokens.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.add, size: 28),
            ),
          );
        },
      ),
    );
  }
}

class _MoneyAppBar extends StatelessWidget {
  final VoidCallback onSettingsTap;
  final VoidCallback onInsightsTap;

  const _MoneyAppBar({
    required this.onSettingsTap,
    required this.onInsightsTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            const SizedBox(width: 48), // Spacer to balance icons
            const Expanded(
              child: Center(
                child: Text(
                  'Money',
                  style: TextStyle(
                    color: NishTokens.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.show_chart,
                color: NishTokens.textSecondary,
              ),
              onPressed: onInsightsTap,
            ),
            IconButton(
              icon: const Icon(
                Icons.settings_outlined,
                color: NishTokens.textSecondary,
              ),
              onPressed: onSettingsTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;

  const _MonthRow({required this.selectedMonth, required this.onMonthChanged});

  @override
  Widget build(BuildContext context) {
    final monthStr = DateFormat('MMMM yyyy').format(selectedMonth);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(
              Icons.chevron_left,
              color: NishTokens.textSecondary,
            ),
            onPressed: () => onMonthChanged(
              DateTime(selectedMonth.year, selectedMonth.month - 1),
            ),
          ),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedMonth,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) onMonthChanged(picked);
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                monthStr,
                style: const TextStyle(
                  color: NishTokens.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.chevron_right,
              color: NishTokens.textSecondary,
            ),
            onPressed: () => onMonthChanged(
              DateTime(selectedMonth.year, selectedMonth.month + 1),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillTabBar extends StatelessWidget {
  final TabController tabController;

  const _PillTabBar({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelPadding: const EdgeInsets.symmetric(horizontal: 16),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: NishTokens.primary,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: NishTokens.textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 13,
        ),
        tabs: const [
          Tab(text: 'Dashboard'),
          Tab(text: 'Calendar'),
          Tab(text: 'Transactions'),
          Tab(text: 'Budgets'),
          Tab(text: 'Goals'),
        ],
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  final MoneyController controller;
  const _DashboardView({required this.controller});

  @override
  Widget build(BuildContext context) {
    final spendMap = controller.getSpendByCategory();
    final budgets = controller.monthlyBudgets;

    int overLimitCount = 0;
    for (final cat in controller.categories) {
      final spend = spendMap[cat.name] ?? 0.0;
      CategoryBudget? budget;
      try {
        budget = budgets.firstWhere((b) => b.categoryId == cat.id);
      } catch (_) {
        budget = null;
      }
      final limit = budget?.limitAmount ?? cat.monthlyLimit ?? 0.0;
      if (limit > 0 && spend > limit) {
        overLimitCount++;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(NishTokens.padding),
      children: [
        if (overLimitCount > 0) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: NishTokens.expense.withAlpha(26),
              borderRadius: NishTokens.borderCircle,
              border: Border.all(color: NishTokens.expense.withAlpha(77)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: NishTokens.expense,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Budget Health',
                        style: TextStyle(
                          color: NishTokens.expense,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '$overLimitCount categories are over limit!',
                        style: TextStyle(
                          color: NishTokens.expense.withAlpha(204),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: NishTokens.spacingMd),
        ],
        MoneySummaryCards(
          income: controller.monthlyIncome,
          expense: controller.monthlyExpense,
          net: controller.netIncome,
        ),
        const SizedBox(height: NishTokens.spacingMd),
        DashboardCard(
          label: 'Wallet Balance',
          amount: controller.totalBalance,
          color: Colors.teal,
          icon: Icons.account_balance_outlined,
        ),
        const SizedBox(height: NishTokens.spacingLg),
        MoneySpendChart(
          spendByCategory: controller.getSpendByCategory(),
          onViewAll: () {
            // Future navigation or tab switch
          },
        ),
        const SizedBox(height: NishTokens.spacingLg),
        Container(
          decoration: BoxDecoration(
            color: NishTokens.surface,
            borderRadius: NishTokens.borderCircle,
            boxShadow: NishTokens.shadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(NishTokens.padding),
                child: Text(
                  'Recent Transactions',
                  style: TextStyle(
                    color: NishTokens.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (controller.monthTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      'No transactions yet.',
                      style: TextStyle(color: NishTokens.textMuted),
                    ),
                  ),
                )
              else
                TransactionList(
                  transactions: controller.monthTransactions.take(5).toList(),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  onDelete: (id) => controller.deleteTransaction(id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 80), // Space for FAB
      ],
    );
  }
}

class _TransactionsListView extends StatefulWidget {
  final MoneyController controller;
  const _TransactionsListView({required this.controller});

  @override
  State<_TransactionsListView> createState() => _TransactionsListViewState();
}

class _TransactionsListViewState extends State<_TransactionsListView> {
  final _searchCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    var transactions = widget.controller.monthTransactions;
    if (_searchCtrl.text.isNotEmpty) {
      transactions = transactions
          .where(
            (t) =>
                (t.note?.toLowerCase().contains(
                      _searchCtrl.text.toLowerCase(),
                    ) ??
                    false) ||
                t.category.toLowerCase().contains(
                  _searchCtrl.text.toLowerCase(),
                ),
          )
          .toList();
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: NishTokens.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search by category or note...',
              hintStyle: const TextStyle(color: NishTokens.textMuted),
              prefixIcon: const Icon(
                Icons.search,
                color: NishTokens.textSecondary,
              ),
              filled: true,
              fillColor: NishTokens.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() {}),
          ),
        ),
        Expanded(
          child: TransactionList(
            transactions: transactions,
            onDelete: (id) => widget.controller.deleteTransaction(id),
          ),
        ),
      ],
    );
  }
}

class _CalendarViewContainer extends StatelessWidget {
  final MoneyController controller;
  const _CalendarViewContainer({required this.controller});

  @override
  Widget build(BuildContext context) {
    return MoneyCalendar(controller: controller);
  }
}
