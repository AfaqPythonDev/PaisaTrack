import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/empty_state.dart';

import '../../../models/savings_account_model.dart';
import '../../../models/savings_goal_model.dart';
import '../../../models/savings_transaction_model.dart';
import '../providers/savings_provider.dart';
import 'account_detail_screen.dart';
import 'add_account_dialog.dart';
import 'add_goal_dialog.dart';

class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  void _showAddProgressDialog(BuildContext context, WidgetRef ref, SavingsGoalModel goal) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Progress to "${goal.goalName}"'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Rs. 0',
            prefixText: 'Rs. ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentGold,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final amt = double.tryParse(controller.text) ?? 0.0;
              if (amt > 0) {
                ref.read(savingsRepositoryProvider).addGoalProgress(goal.id, amt);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Goal progress updated ✓'),
                    backgroundColor: AppColors.accentGold,
                  ),
                );
              }
            },
            child: const Text('Add Progress'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final accountsAsync = ref.watch(savingsAccountsProvider);
    final allTxsAsync = ref.watch(allSavingsTransactionsProvider);
    final goalsAsync = ref.watch(savingsGoalsProvider);
    final monthContribAsync = ref.watch(monthSavingsContributionProvider(currentMonth));

    final accounts = accountsAsync.asData?.value ?? [];
    final allTxs = allTxsAsync.asData?.value ?? [];
    final goals = goalsAsync.asData?.value ?? [];
    final monthContrib = monthContribAsync.asData?.value ?? 0.0;

    // Calculate total net savings across accounts
    double totalNetSavings = 0.0;
    for (final acc in accounts) {
      final accTxs = allTxs.where((t) => t.accountId == acc.id);
      double deposits = 0.0;
      double withdrawals = 0.0;
      for (final t in accTxs) {
        if (t.type == SavingsTransactionType.deposit) {
          deposits += t.amount;
        } else {
          withdrawals += t.amount;
        }
      }
      totalNetSavings += (acc.startingBalance + deposits - withdrawals);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Blue/Emerald Gradient Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(left: 20, right: 20, top: 60, bottom: 40),
              decoration: const BoxDecoration(
                gradient: AppColors.savingsGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL NET SAVINGS & ASSETS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyUtils.formatPKR(totalNetSavings),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up_rounded, color: AppColors.accentGold, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'This Month\'s Contribution: ${CurrencyUtils.formatSignedPKR(monthContrib)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Accounts Header + Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Savings & Portfolios',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.savings,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => const AddAccountDialog(),
                          );
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Account', style: TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (accounts.isEmpty)
                    EmptyState(
                      icon: Icons.account_balance_rounded,
                      title: 'No savings accounts yet',
                      message: 'Add your bank account, committee, gold or investments to track total wealth.',
                      buttonText: 'Add First Account',
                      onButtonPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => const AddAccountDialog(),
                        );
                      },
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: accounts.length,
                      itemBuilder: (context, index) {
                        final acc = accounts[index];
                        final accTxs = allTxs.where((t) => t.accountId == acc.id);

                        double deposits = 0.0;
                        double withdrawals = 0.0;
                        for (final t in accTxs) {
                          if (t.type == SavingsTransactionType.deposit) {
                            deposits += t.amount;
                          } else {
                            withdrawals += t.amount;
                          }
                        }

                        final bal = acc.startingBalance + deposits - withdrawals;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.divider),
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: ListTile(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AccountDetailScreen(account: acc),
                                ),
                              );
                            },
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.savings.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(acc.type.iconEmoji, style: const TextStyle(fontSize: 22)),
                            ),
                            title: Text(
                              acc.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              acc.type.displayName,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyUtils.formatPKR(bal),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: bal < 0 ? AppColors.expense : AppColors.textPrimary,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 28),

                  // Savings Goals Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Savings Goals 🎯',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => const AddGoalDialog(),
                          );
                        },
                        icon: const Icon(Icons.add, size: 18, color: AppColors.accentGold),
                        label: const Text(
                          'Add Goal',
                          style: TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (goals.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: const Center(
                        child: Text(
                          'No goals set yet. Tap + Add Goal to start.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        double currentVal = goal.manualProgress;

                        if (goal.accountId != null) {
                          final accTxs = allTxs.where((t) => t.accountId == goal.accountId);
                          double d = 0, w = 0;
                          for (final t in accTxs) {
                            if (t.type == SavingsTransactionType.deposit) d += t.amount;
                            if (t.type == SavingsTransactionType.withdrawal) w += t.amount;
                          }
                          currentVal = d - w;
                        }

                        final pct = goal.targetAmount > 0
                            ? (currentVal / goal.targetAmount).clamp(0.0, 1.0)
                            : 0.0;
                        final daysLeft = goal.targetDate.difference(DateTime.now()).inDays;

                        // Check behind pace: (saved/target) < (elapsed/totalDuration)
                        final totalDays = goal.targetDate.difference(goal.createdAt).inDays;
                        final elapsedDays = DateTime.now().difference(goal.createdAt).inDays;
                        final expectedPct = totalDays > 0 ? (elapsedDays / totalDays).clamp(0.0, 1.0) : 0.0;
                        final isBehindPace = pct < expectedPct && daysLeft > 0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.divider),
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      goal.goalName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (isBehindPace)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color: AppColors.expense.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Behind pace',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.expense,
                                        ),
                                      ),
                                    ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textSecondary, size: 20),
                                    onPressed: () {
                                      ref.read(savingsRepositoryProvider).deleteGoal(goal.id);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${CurrencyUtils.formatPKR(currentVal)} / ${CurrencyUtils.formatPKR(goal.targetAmount)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                      fontFeatures: [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                  Text(
                                    '${(pct * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.accentGold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: pct,
                                  minHeight: 10,
                                  backgroundColor: AppColors.divider,
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentGold),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    daysLeft > 0 ? '$daysLeft days remaining' : 'Target date reached',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                  if (goal.accountId == null)
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () => _showAddProgressDialog(context, ref, goal),
                                      icon: const Icon(Icons.add, size: 14, color: AppColors.accentGold),
                                      label: const Text(
                                        'Add Progress',
                                        style: TextStyle(fontSize: 12, color: AppColors.accentGold, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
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
