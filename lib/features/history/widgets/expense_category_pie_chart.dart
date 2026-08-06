import 'package:fl_chart/fl_chart.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/constants/categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../models/expense_model.dart';

class CategoryExpenseSummary {
  final CategoryItem category;
  final double totalAmount;
  final double percentage;

  CategoryExpenseSummary({
    required this.category,
    required this.totalAmount,
    required this.percentage,
  });
}

class ExpenseCategoryPieChart extends StatefulWidget {
  final List<ExpenseModel> expenses;

  const ExpenseCategoryPieChart({super.key, required this.expenses});

  @override
  State<ExpenseCategoryPieChart> createState() => _ExpenseCategoryPieChartState();
}

class _ExpenseCategoryPieChartState extends State<ExpenseCategoryPieChart> {
  int _touchedIndex = -1;

  List<CategoryExpenseSummary> get _summaries {
    final Map<String, double> categoryTotals = {};
    double totalAll = 0.0;

    for (final exp in widget.expenses) {
      categoryTotals[exp.categoryId] = (categoryTotals[exp.categoryId] ?? 0.0) + exp.amount;
      totalAll += exp.amount;
    }

    if (totalAll == 0.0) return [];

    final list = <CategoryExpenseSummary>[];
    categoryTotals.forEach((catId, amount) {
      final cat = AppCategories.getExpenseCategory(catId);
      list.add(CategoryExpenseSummary(
        category: cat,
        totalAmount: amount,
        percentage: (amount / totalAll) * 100,
      ));
    });

    list.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final summaries = _summaries;

    if (summaries.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: const Column(
          children: [
            Icon(Icons.pie_chart_outline_rounded, size: 40, color: AppColors.textSecondary),
            SizedBox(height: 8),
            Text(
              'No expense data for this period',
              style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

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
          const Text(
            'Spending Breakdown',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (FlTouchEvent event, pieTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          pieTouchResponse == null ||
                          pieTouchResponse.touchedSection == null) {
                        _touchedIndex = -1;
                        return;
                      }
                      _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
                borderData: FlBorderData(show: false),
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                sections: List.generate(summaries.length, (i) {
                  final isTouched = i == _touchedIndex;
                  final fontSize = isTouched ? 16.0 : 12.0;
                  final radius = isTouched ? 54.0 : 46.0;
                  final item = summaries[i];

                  return PieChartSectionData(
                    color: item.category.color,
                    value: item.totalAmount,
                    title: '${item.percentage.toStringAsFixed(0)}%',
                    radius: radius,
                    titleStyle: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: summaries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = summaries[index];
              return Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: item.category.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    item.category.emoji,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.category.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    CurrencyUtils.formatPKR(item.totalAmount),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 48,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${item.percentage.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
