import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../models/expense_model.dart';
import '../../../models/income_model.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../income/providers/income_provider.dart';
import '../providers/savings_provider.dart';

class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(savingsModeProvider);
    final selectedDate = ref.watch(savingsDateProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Savings Overview',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mode Selector: Monthly vs Yearly
            _buildModeSelector(context, ref, mode),
            const SizedBox(height: 16),

            // Date Selector Bar
            _buildDateSelector(context, ref, mode, selectedDate),
            const SizedBox(height: 20),

            // Content based on Mode
            if (mode == SavingsMode.monthly)
              _MonthlySavingsView(selectedDate: selectedDate)
            else
              _YearlySavingsView(selectedYear: selectedDate.year),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector(BuildContext context, WidgetRef ref, SavingsMode currentMode) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(savingsModeProvider.notifier).state = SavingsMode.monthly,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: currentMode == SavingsMode.monthly ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_view_month_rounded,
                      size: 18,
                      color: currentMode == SavingsMode.monthly ? Colors.white : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Monthly Savings',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: currentMode == SavingsMode.monthly ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(savingsModeProvider.notifier).state = SavingsMode.yearly,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: currentMode == SavingsMode.yearly ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: currentMode == SavingsMode.yearly ? Colors.white : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Yearly Savings',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: currentMode == SavingsMode.yearly ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(
    BuildContext context,
    WidgetRef ref,
    SavingsMode mode,
    DateTime selectedDate,
  ) {
    final dateText = mode == SavingsMode.monthly
        ? DateFormat('MMMM yyyy').format(selectedDate)
        : DateFormat('yyyy').format(selectedDate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
            onPressed: () {
              if (mode == SavingsMode.monthly) {
                ref.read(savingsDateProvider.notifier).state =
                    DateTime(selectedDate.year, selectedDate.month - 1);
              } else {
                ref.read(savingsDateProvider.notifier).state =
                    DateTime(selectedDate.year - 1, selectedDate.month);
              }
            },
          ),
          GestureDetector(
            onTap: () async {
              if (mode == SavingsMode.monthly) {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  ref.read(savingsDateProvider.notifier).state = picked;
                }
              } else {
                // Pick Year
                showDialog(
                  context: context,
                  builder: (dialogCtx) {
                    return AlertDialog(
                      title: const Text('Select Year'),
                      content: SizedBox(
                        width: 300,
                        height: 300,
                        child: YearPicker(
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                          selectedDate: selectedDate,
                          onChanged: (DateTime dateTime) {
                            ref.read(savingsDateProvider.notifier).state = dateTime;
                            Navigator.pop(dialogCtx);
                          },
                        ),
                      ),
                    );
                  },
                );
              }
            },
            child: Row(
              children: [
                const Icon(Icons.edit_calendar_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  dateText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
            onPressed: () {
              if (mode == SavingsMode.monthly) {
                ref.read(savingsDateProvider.notifier).state =
                    DateTime(selectedDate.year, selectedDate.month + 1);
              } else {
                ref.read(savingsDateProvider.notifier).state =
                    DateTime(selectedDate.year + 1, selectedDate.month);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MonthlySavingsView extends ConsumerWidget {
  final DateTime selectedDate;

  const _MonthlySavingsView({required this.selectedDate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(monthExpensesProvider(selectedDate));
    final incomesAsync = ref.watch(monthIncomesProvider(selectedDate));

    final expenses = expensesAsync.asData?.value ?? [];
    final incomes = incomesAsync.asData?.value ?? [];

    final totalIncome = incomes.fold<double>(0.0, (sum, i) => sum + i.amount);
    final totalExpense = expenses.fold<double>(0.0, (sum, e) => sum + e.amount);
    final netSavings = totalIncome - totalExpense;

    return Column(
      children: [
        // Net Savings Summary Hero Card
        _SavingsHeroCard(
          title: 'MONTHLY NET SAVINGS',
          netSavings: netSavings,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
        ),
        const SizedBox(height: 16),

        // Income vs Expense Stats Row
        _IncomeExpenseRow(
          totalIncome: totalIncome,
          totalExpense: totalExpense,
        ),
        const SizedBox(height: 24),

        // Savings Health & Breakdown
        _MonthlyBreakdownCard(
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          netSavings: netSavings,
          incomeCount: incomes.length,
          expenseCount: expenses.length,
        ),
      ],
    );
  }
}

class _YearlySavingsView extends ConsumerWidget {
  final int selectedYear;

  const _YearlySavingsView({required this.selectedYear});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(yearlyExpensesProvider(selectedYear));
    final incomesAsync = ref.watch(yearlyIncomesProvider(selectedYear));

    final expenses = expensesAsync.asData?.value ?? [];
    final incomes = incomesAsync.asData?.value ?? [];

    final totalIncome = incomes.fold<double>(0.0, (sum, i) => sum + i.amount);
    final totalExpense = expenses.fold<double>(0.0, (sum, e) => sum + e.amount);
    final netSavings = totalIncome - totalExpense;

    return Column(
      children: [
        // Yearly Net Savings Hero Card
        _SavingsHeroCard(
          title: 'YEARLY NET SAVINGS ($selectedYear)',
          netSavings: netSavings,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
        ),
        const SizedBox(height: 16),

        // Income vs Expense Stats Row
        _IncomeExpenseRow(
          totalIncome: totalIncome,
          totalExpense: totalExpense,
        ),
        const SizedBox(height: 24),

        // 12 Months Breakdown List
        _YearlyMonthsBreakdownList(
          selectedYear: selectedYear,
          allExpenses: expenses,
          allIncomes: incomes,
        ),
      ],
    );
  }
}

class _SavingsHeroCard extends StatelessWidget {
  final String title;
  final double netSavings;
  final double totalIncome;
  final double totalExpense;

  const _SavingsHeroCard({
    required this.title,
    required this.netSavings,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    final isDeficit = netSavings < 0;
    final savingsRatio = totalIncome > 0 ? (netSavings / totalIncome * 100) : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: isDeficit
            ? const LinearGradient(
                colors: [Color(0xFF7F1D1D), Color(0xFF991B1B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : AppColors.savingsGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDeficit
                      ? Colors.red.shade900.withOpacity(0.8)
                      : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDeficit ? Icons.warning_amber_rounded : Icons.savings_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isDeficit ? 'Deficit / Exceeded' : 'Healthy Savings',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Savings Value (Displays negative in red/white if deficit)
          Text(
            CurrencyUtils.formatPKR(netSavings),
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: isDeficit ? const Color(0xFFFF9999) : Colors.white,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 12),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),

          // Details Subtext
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isDeficit
                    ? 'Expenses exceeded income by ${CurrencyUtils.formatPKR(netSavings.abs())}'
                    : 'Savings Rate: ${savingsRatio.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDeficit ? const Color(0xFFFFD1D1) : Colors.white.withOpacity(0.9),
                ),
              ),
              if (!isDeficit && totalIncome > 0)
                const Icon(
                  Icons.trending_up_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              if (isDeficit)
                const Icon(
                  Icons.trending_down_rounded,
                  color: Color(0xFFFF9999),
                  size: 20,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IncomeExpenseRow extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;

  const _IncomeExpenseRow({
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.income.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_upward_rounded,
                    color: AppColors.income,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Income',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          CurrencyUtils.formatPKR(totalIncome),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.income,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.expense.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_downward_rounded,
                    color: AppColors.expense,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Expenses',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          CurrencyUtils.formatPKR(totalExpense),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.expense,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthlyBreakdownCard extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final double netSavings;
  final int incomeCount;
  final int expenseCount;

  const _MonthlyBreakdownCard({
    required this.totalIncome,
    required this.totalExpense,
    required this.netSavings,
    required this.incomeCount,
    required this.expenseCount,
  });

  @override
  Widget build(BuildContext context) {
    final expensePercentage = totalIncome > 0
        ? (totalExpense / totalIncome * 100).clamp(0.0, 100.0)
        : (totalExpense > 0 ? 100.0 : 0.0);

    return Container(
      width: double.infinity,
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
            'Financial Health Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // Budget utilization bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Expense vs Income Ratio',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              Text(
                '${expensePercentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: expensePercentage > 100 ? AppColors.expense : AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (expensePercentage / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(
                expensePercentage > 100
                    ? AppColors.expense
                    : (expensePercentage > 80 ? Colors.orange : AppColors.income),
              ),
            ),
          ),
          const SizedBox(height: 20),

          const Divider(color: AppColors.divider),
          const SizedBox(height: 12),

          // Activity Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Incomes Logged', '$incomeCount', AppColors.income),
              Container(height: 30, width: 1, color: AppColors.divider),
              _buildStatItem('Expenses Logged', '$expenseCount', AppColors.expense),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _YearlyMonthsBreakdownList extends StatelessWidget {
  final int selectedYear;
  final List<ExpenseModel> allExpenses;
  final List<IncomeModel> allIncomes;

  const _YearlyMonthsBreakdownList({
    required this.selectedYear,
    required this.allExpenses,
    required this.allIncomes,
  });

  @override
  Widget build(BuildContext context) {
    final months = List.generate(12, (index) => index + 1);

    return Container(
      width: double.infinity,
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
              Text(
                '12-Month Breakdown ($selectedYear)',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Icon(Icons.analytics_rounded, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: months.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.divider),
            itemBuilder: (context, index) {
              final monthNum = months[index];
              final monthDate = DateTime(selectedYear, monthNum);
              final monthName = DateFormat('MMMM').format(monthDate);

              final monthIncomes = allIncomes
                  .where((i) => i.date.month == monthNum)
                  .fold<double>(0.0, (sum, i) => sum + i.amount);

              final monthExpenses = allExpenses
                  .where((e) => e.date.month == monthNum)
                  .fold<double>(0.0, (sum, e) => sum + e.amount);

              final monthSavings = monthIncomes - monthExpenses;
              final isDeficit = monthSavings < 0;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDeficit
                                ? AppColors.expense.withOpacity(0.1)
                                : (monthSavings > 0
                                    ? AppColors.income.withOpacity(0.1)
                                    : AppColors.divider),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              monthName.substring(0, 3),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDeficit
                                    ? AppColors.expense
                                    : (monthSavings > 0
                                        ? AppColors.income
                                        : AppColors.textSecondary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              monthName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'In: ${CurrencyUtils.formatPKR(monthIncomes)} | Out: ${CurrencyUtils.formatPKR(monthExpenses)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Savings column for that month
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyUtils.formatPKR(monthSavings),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDeficit ? AppColors.expense : AppColors.income,
                          ),
                        ),
                        if (isDeficit)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.expense.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Deficit',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.expense,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
