import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../models/expense_model.dart';
import '../../../models/income_model.dart';

class TransactionItemData {
  final String id;
  final String title;
  final String categoryName;
  final String emoji;
  final double amount;
  final DateTime date;
  final bool isIncome;
  final Object rawObject;

  TransactionItemData({
    required this.id,
    required this.title,
    required this.categoryName,
    required this.emoji,
    required this.amount,
    required this.date,
    required this.isIncome,
    required this.rawObject,
  });
}

class RecentTransactionsList extends StatelessWidget {
  final List<ExpenseModel> expenses;
  final List<IncomeModel> incomes;
  final VoidCallback onViewAllTap;
  final Function(Object transaction)? onItemTap;

  const RecentTransactionsList({
    super.key,
    required this.expenses,
    required this.incomes,
    required this.onViewAllTap,
    this.onItemTap,
  });

  List<TransactionItemData> get _combinedList {
    final items = <TransactionItemData>[];

    for (final exp in expenses) {
      final cat = AppCategories.getExpenseCategory(exp.categoryId);
      items.add(TransactionItemData(
        id: exp.id,
        title: exp.subcategory.isNotEmpty ? exp.subcategory : cat.name,
        categoryName: cat.name,
        emoji: cat.emoji,
        amount: exp.amount,
        date: exp.date,
        isIncome: false,
        rawObject: exp,
      ));
    }

    for (final inc in incomes) {
      final cat = AppCategories.getIncomeCategory(inc.categoryId);
      items.add(TransactionItemData(
        id: inc.id,
        title: inc.note.isNotEmpty ? inc.note : cat.name,
        categoryName: cat.name,
        emoji: cat.emoji,
        amount: inc.amount,
        date: inc.date,
        isIncome: true,
        rawObject: inc,
      ));
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _combinedList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: onViewAllTap,
              child: const Text(
                'View All',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
            ),
            child: const Column(
              children: [
                Icon(Icons.history_rounded, size: 36, color: AppColors.textSecondary),
                SizedBox(height: 8),
                Text(
                  'No transactions yet',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
              boxShadow: AppTheme.cardShadow,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.divider),
              itemBuilder: (context, index) {
                final item = items[index];
                final formattedDate = DateFormat('MMM d, h:mm a').format(item.date);

                return ListTile(
                  onTap: () {
                    if (onItemTap != null) onItemTap!(item.rawObject);
                  },
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: item.isIncome
                          ? AppColors.income.withOpacity(0.1)
                          : AppColors.expense.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      item.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    '${item.categoryName} • $formattedDate',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: Text(
                    item.isIncome
                        ? CurrencyUtils.formatSignedPKR(item.amount)
                        : CurrencyUtils.formatPKR(-item.amount),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: item.isIncome ? AppColors.income : AppColors.expense,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
