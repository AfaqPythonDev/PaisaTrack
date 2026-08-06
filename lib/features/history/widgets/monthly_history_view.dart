import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../models/expense_model.dart';
import '../../../models/income_model.dart';
import 'expense_category_pie_chart.dart';
import 'income_vs_expense_bar_chart.dart';

class MonthlyHistoryView extends StatefulWidget {
  final List<ExpenseModel> monthExpenses;
  final List<IncomeModel> monthIncomes;
  final List<ExpenseModel> allExpenses;
  final List<IncomeModel> allIncomes;
  final double savedThisMonth;
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;

  const MonthlyHistoryView({
    super.key,
    required this.monthExpenses,
    required this.monthIncomes,
    required this.allExpenses,
    required this.allIncomes,
    required this.savedThisMonth,
    required this.selectedMonth,
    required this.onMonthChanged,
  });

  @override
  State<MonthlyHistoryView> createState() => _MonthlyHistoryViewState();
}

class _MonthlyHistoryViewState extends State<MonthlyHistoryView> {
  void _prevMonth() {
    final prev = DateTime(widget.selectedMonth.year, widget.selectedMonth.month - 1, 1);
    widget.onMonthChanged(prev);
  }

  void _nextMonth() {
    final next = DateTime(widget.selectedMonth.year, widget.selectedMonth.month + 1, 1);
    if (next.isBefore(DateTime.now().add(const Duration(days: 1)))) {
      widget.onMonthChanged(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalIncome = widget.monthIncomes.fold<double>(0, (sum, i) => sum + i.amount);
    final totalExpense = widget.monthExpenses.fold<double>(0, (sum, e) => sum + e.amount);
    final netBalance = totalIncome - totalExpense;
    final isNegative = netBalance < 0;

    final isCurrentMonth = widget.selectedMonth.year == DateTime.now().year &&
        widget.selectedMonth.month == DateTime.now().month;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        children: [
          // Month Selector Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _prevMonth,
                  icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(widget.selectedMonth),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: isCurrentMonth ? null : _nextMonth,
                  icon: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: isCurrentMonth ? AppColors.divider : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 4 Summary Grid Cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              // Total Income
              _SummaryMiniCard(
                title: 'Total Income',
                amount: CurrencyUtils.formatPKR(totalIncome),
                color: AppColors.income,
                icon: Icons.south_west_rounded,
              ),
              // Total Expense
              _SummaryMiniCard(
                title: 'Total Spent',
                amount: CurrencyUtils.formatPKR(totalExpense),
                color: AppColors.expense,
                icon: Icons.north_east_rounded,
              ),
              // Monthly Balance (RED IF NEGATIVE!)
              _SummaryMiniCard(
                title: 'Net Balance',
                amount: CurrencyUtils.formatPKR(netBalance),
                color: isNegative ? AppColors.expense : AppColors.primary,
                icon: isNegative ? Icons.warning_rounded : Icons.account_balance_wallet_rounded,
              ),
              // Total Saved (Separate card!)
              _SummaryMiniCard(
                title: 'Saved Month',
                amount: CurrencyUtils.formatPKR(widget.savedThisMonth),
                color: AppColors.savings,
                icon: Icons.savings_rounded,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Expense Pie Chart
          ExpenseCategoryPieChart(expenses: widget.monthExpenses),

          const SizedBox(height: 24),

          // 6-Month Income vs Expense Bar Chart
          IncomeVsExpenseBarChart(
            allExpenses: widget.allExpenses,
            allIncomes: widget.allIncomes,
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _SummaryMiniCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;
  final IconData icon;

  const _SummaryMiniCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
