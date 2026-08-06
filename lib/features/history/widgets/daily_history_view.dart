import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../models/expense_model.dart';
import '../../../models/income_model.dart';
import '../../expenses/screens/add_expense_screen.dart';
import '../../income/screens/add_income_screen.dart';

class DailyHistoryView extends StatefulWidget {
  final List<ExpenseModel> allExpenses;
  final List<IncomeModel> allIncomes;
  final Function(String id) onDeleteExpense;
  final Function(String id) onDeleteIncome;

  const DailyHistoryView({
    super.key,
    required this.allExpenses,
    required this.allIncomes,
    required this.onDeleteExpense,
    required this.onDeleteIncome,
  });

  @override
  State<DailyHistoryView> createState() => _DailyHistoryViewState();
}

class _DailyHistoryViewState extends State<DailyHistoryView> {
  DateTime _selectedDate = DateTime.now();

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<ExpenseModel> get _dayExpenses {
    return widget.allExpenses.where((e) => _isSameDay(e.date, _selectedDate)).toList();
  }

  List<IncomeModel> get _dayIncomes {
    return widget.allIncomes.where((i) => _isSameDay(i.date, _selectedDate)).toList();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final dayExpenses = _dayExpenses;
    final dayIncomes = _dayIncomes;

    final totalSpentDay = dayExpenses.fold<double>(0, (sum, e) => sum + e.amount);
    final totalReceivedDay = dayIncomes.fold<double>(0, (sum, i) => sum + i.amount);

    // Group day expenses by category
    final Map<String, double> catMap = {};
    for (final e in dayExpenses) {
      catMap[e.categoryId] = (catMap[e.categoryId] ?? 0.0) + e.amount;
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with date picker button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
                ),
              ],
            ),
          ),

          // Horizontal Calendar Strip
          SizedBox(
            height: 74,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: daysInMonth,
              itemBuilder: (context, index) {
                final dayNum = index + 1;
                final date = DateTime(now.year, now.month, dayNum);
                final isSelected = _isSameDay(date, _selectedDate);

                final hasTransactions = widget.allExpenses.any((e) => _isSameDay(e.date, date)) ||
                    widget.allIncomes.any((i) => _isSameDay(i.date, date));

                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: Container(
                    width: 54,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.divider,
                      ),
                      boxShadow: isSelected ? AppTheme.cardShadow : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('E').format(date),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white70 : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$dayNum',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasTransactions
                                ? (isSelected ? AppColors.accentGold : AppColors.primary)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // Day Summary Header Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Spent Today',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          CurrencyUtils.formatPKR(totalSpentDay),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.expense,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 36, color: AppColors.divider),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Received Today',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyUtils.formatPKR(totalReceivedDay),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.income,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Category-wise Breakdown for Selected Day
          if (catMap.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Category Breakdown',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...catMap.entries.map((entry) {
                      final cat = AppCategories.getExpenseCategory(entry.key);
                      final amt = entry.value;
                      final pct = totalSpentDay > 0 ? (amt / totalSpentDay) : 0.0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(cat.emoji, style: const TextStyle(fontSize: 16)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    cat.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  CurrencyUtils.formatPKR(amt),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.expense,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct,
                                backgroundColor: AppColors.divider,
                                valueColor: AlwaysStoppedAnimation<Color>(cat.color),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Transaction list for selected day
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Day Transactions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (dayExpenses.isEmpty && dayIncomes.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: const Center(
                      child: Text(
                        'No transactions recorded for this day',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        ...dayExpenses.map((exp) {
                          final cat = AppCategories.getExpenseCategory(exp.categoryId);
                          return ListTile(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddExpenseScreen(initialExpense: exp),
                                ),
                              );
                            },
                            onLongPress: () {
                              ConfirmDialog.show(
                                context,
                                title: 'Delete Expense?',
                                message: 'Are you sure you want to delete this expense of ${CurrencyUtils.formatPKR(exp.amount)}?',
                                onConfirm: () => widget.onDeleteExpense(exp.id),
                              );
                            },
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.expense.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                            ),
                            title: Text(
                              exp.subcategory,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            subtitle: Text(exp.note.isNotEmpty ? exp.note : cat.name),
                            trailing: Text(
                              CurrencyUtils.formatPKR(-exp.amount),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.expense,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          );
                        }),
                        ...dayIncomes.map((inc) {
                          final cat = AppCategories.getIncomeCategory(inc.categoryId);
                          return ListTile(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddIncomeScreen(initialIncome: inc),
                                ),
                              );
                            },
                            onLongPress: () {
                              ConfirmDialog.show(
                                context,
                                title: 'Delete Income?',
                                message: 'Are you sure you want to delete this income of ${CurrencyUtils.formatPKR(inc.amount)}?',
                                onConfirm: () => widget.onDeleteIncome(inc.id),
                              );
                            },
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.income.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                            ),
                            title: Text(
                              cat.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            subtitle: Text(inc.note.isNotEmpty ? inc.note : 'Income'),
                            trailing: Text(
                              CurrencyUtils.formatSignedPKR(inc.amount),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.income,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
