import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../income/providers/income_provider.dart';
import '../../savings/providers/savings_provider.dart';
import '../widgets/balance_hero_card.dart';
import '../widgets/spent_vs_saved_cards.dart';
import '../widgets/recent_transactions_list.dart';

class HomeScreen extends ConsumerWidget {
  final VoidCallback onNavigateToHistory;
  final VoidCallback onNavigateToSavings;
  final Function(Object item)? onEditTransaction;

  const HomeScreen({
    super.key,
    required this.onNavigateToHistory,
    required this.onNavigateToSavings,
    this.onEditTransaction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final monthName = DateFormat('MMMM yyyy').format(now);
    final userNameAsync = ref.watch(userNameProvider);

    final expensesAsync = ref.watch(monthExpensesProvider(currentMonth));
    final incomesAsync = ref.watch(monthIncomesProvider(currentMonth));
    final monthSavingsAsync = ref.watch(monthSavingsContributionProvider(currentMonth));

    final expenses = expensesAsync.asData?.value ?? [];
    final incomes = incomesAsync.asData?.value ?? [];
    final savedThisMonth = monthSavingsAsync.asData?.value ?? 0.0;

    final totalIncome = incomes.fold<double>(0.0, (sum, i) => sum + i.amount);
    final totalExpense = expenses.fold<double>(0.0, (sum, e) => sum + e.amount);

    final firstName = userNameAsync.when(
      data: (name) => name.split(' ').first,
      loading: () => 'User',
      error: (_, __) => 'User',
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Emerald Gradient Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(left: 20, right: 20, top: 60, bottom: 48),
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assalam-o-Alaikum, $firstName 👋',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            monthName,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Overlapping Balance Hero Card
            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BalanceHeroCard(
                  incomeAmount: totalIncome,
                  expenseAmount: totalExpense,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Spent vs Saved Side-by-Side Cards (NEVER COMBINED!)
                  SpentVsSavedCards(
                    spentAmount: totalExpense,
                    savedAmount: savedThisMonth,
                    onSpentTap: onNavigateToHistory,
                    onSavedTap: onNavigateToSavings,
                  ),

                  const SizedBox(height: 24),

                  // Recent Activity List
                  RecentTransactionsList(
                    expenses: expenses,
                    incomes: incomes,
                    onViewAllTap: onNavigateToHistory,
                    onItemTap: onEditTransaction,
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
