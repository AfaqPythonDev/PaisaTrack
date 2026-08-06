import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../expenses/screens/add_expense_screen.dart';
import '../../income/screens/add_income_screen.dart';

class QuickActionBottomSheet extends StatelessWidget {
  final VoidCallback? onAddSavingTap;

  const QuickActionBottomSheet({super.key, this.onAddSavingTap});

  static void show(BuildContext context, {VoidCallback? onAddSavingTap}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => QuickActionBottomSheet(onAddSavingTap: onAddSavingTap),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Quick Action',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'What would you like to record?',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // Giant Button 1: Add Expense
          _ActionButton(
            label: 'Add Expense',
            icon: Icons.remove_circle_outline_rounded,
            color: AppColors.expense,
            bgColor: AppColors.expense.withOpacity(0.08),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
              );
            },
          ),
          const SizedBox(height: 12),

          // Giant Button 2: Add Income
          _ActionButton(
            label: 'Add Income',
            icon: Icons.add_circle_outline_rounded,
            color: AppColors.income,
            bgColor: AppColors.income.withOpacity(0.08),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
              );
            },
          ),
          const SizedBox(height: 12),

          // Giant Button 3: Add Saving
          _ActionButton(
            label: 'Add Saving / Deposit',
            icon: Icons.account_balance_rounded,
            color: AppColors.savings,
            bgColor: AppColors.savings.withOpacity(0.08),
            onTap: () {
              Navigator.of(context).pop();
              if (onAddSavingTap != null) {
                onAddSavingTap!();
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios_rounded, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
