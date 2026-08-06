import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../income/providers/income_provider.dart';
import '../../savings/providers/savings_provider.dart';
import '../widgets/daily_history_view.dart';
import '../widgets/monthly_history_view.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _toggleIndex = 0; // 0 = Daily, 1 = Monthly
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final allExpensesAsync = ref.watch(allExpensesProvider);
    final allIncomesAsync = ref.watch(allIncomesProvider);
    final monthExpensesAsync = ref.watch(monthExpensesProvider(_selectedMonth));
    final monthIncomesAsync = ref.watch(monthIncomesProvider(_selectedMonth));
    final savedMonthAsync = ref.watch(monthSavingsContributionProvider(_selectedMonth));

    final allExpenses = allExpensesAsync.asData?.value ?? [];
    final allIncomes = allIncomesAsync.asData?.value ?? [];
    final monthExpenses = monthExpensesAsync.asData?.value ?? [];
    final monthIncomes = monthIncomesAsync.asData?.value ?? [];
    final savedThisMonth = savedMonthAsync.asData?.value ?? 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Financial History', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _toggleIndex = 0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: _toggleIndex == 0 ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Daily',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _toggleIndex == 0 ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _toggleIndex = 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: _toggleIndex == 1 ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Monthly',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _toggleIndex == 1 ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: _toggleIndex == 0
          ? DailyHistoryView(
              allExpenses: allExpenses,
              allIncomes: allIncomes,
              onDeleteExpense: (id) {
                ref.read(expenseRepositoryProvider).deleteExpense(id);
              },
              onDeleteIncome: (id) {
                ref.read(incomeRepositoryProvider).deleteIncome(id);
              },
            )
          : MonthlyHistoryView(
              monthExpenses: monthExpenses,
              monthIncomes: monthIncomes,
              allExpenses: allExpenses,
              allIncomes: allIncomes,
              savedThisMonth: savedThisMonth,
              selectedMonth: _selectedMonth,
              onMonthChanged: (m) => setState(() => _selectedMonth = m),
            ),
    );
  }
}
