import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../models/expense_model.dart';
import '../../../models/income_model.dart';

class MonthlyComparison {
  final DateTime month;
  final double income;
  final double expense;

  MonthlyComparison({
    required this.month,
    required this.income,
    required this.expense,
  });
}

class IncomeVsExpenseBarChart extends StatelessWidget {
  final List<ExpenseModel> allExpenses;
  final List<IncomeModel> allIncomes;

  const IncomeVsExpenseBarChart({
    super.key,
    required this.allExpenses,
    required this.allIncomes,
  });

  List<MonthlyComparison> get _last6MonthsData {
    final now = DateTime.now();
    final list = <MonthlyComparison>[];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final monthEnd = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

      final monthIncomes = allIncomes.where(
        (inc) => inc.date.isAfter(month.subtract(const Duration(seconds: 1))) &&
            inc.date.isBefore(monthEnd),
      );

      final monthExpenses = allExpenses.where(
        (exp) => exp.date.isAfter(month.subtract(const Duration(seconds: 1))) &&
            exp.date.isBefore(monthEnd),
      );

      final incTotal = monthIncomes.fold<double>(0, (sum, item) => sum + item.amount);
      final expTotal = monthExpenses.fold<double>(0, (sum, item) => sum + item.amount);

      list.add(MonthlyComparison(
        month: month,
        income: incTotal,
        expense: expTotal,
      ));
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final data = _last6MonthsData;
    double maxVal = 0.0;
    for (final d in data) {
      if (d.income > maxVal) maxVal = d.income;
      if (d.expense > maxVal) maxVal = d.expense;
    }
    if (maxVal == 0.0) maxVal = 10000;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '6-Month Trend',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  _LegendDot(color: AppColors.income, label: 'Income'),
                  const SizedBox(width: 12),
                  _LegendDot(color: AppColors.expense, label: 'Expense'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal * 1.15,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => Colors.black87,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = data[groupIndex];
                      final isIncome = rodIndex == 0;
                      final label = isIncome ? 'Income' : 'Expense';
                      final val = isIncome ? item.income : item.expense;
                      return BarTooltipItem(
                        '$label\n${CurrencyUtils.formatPKR(val)}',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= data.length) return const SizedBox.shrink();
                        final m = data[index].month;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            DateFormat('MMM').format(m),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(data.length, (index) {
                  final item = data[index];
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: item.income,
                        color: AppColors.income,
                        width: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      BarChartRodData(
                        toY: item.expense,
                        color: AppColors.expense,
                        width: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
