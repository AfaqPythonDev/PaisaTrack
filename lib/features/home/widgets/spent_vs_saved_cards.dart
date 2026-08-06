import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/stat_card.dart';

class SpentVsSavedCards extends StatelessWidget {
  final double spentAmount;
  final double savedAmount;
  final VoidCallback onSpentTap;
  final VoidCallback onSavedTap;

  const SpentVsSavedCards({
    super.key,
    required this.spentAmount,
    required this.savedAmount,
    required this.onSpentTap,
    required this.onSavedTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Spent this month',
            amount: CurrencyUtils.formatPKR(spentAmount),
            icon: Icons.trending_down_rounded,
            iconColor: AppColors.expense,
            iconBgColor: const Color(0xFFFCE8E6),
            onTap: onSpentTap,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: StatCard(
            title: 'Saved this month',
            amount: CurrencyUtils.formatPKR(savedAmount),
            icon: Icons.account_balance_rounded,
            iconColor: AppColors.savings,
            iconBgColor: const Color(0xFFE8F0FE),
            onTap: onSavedTap,
          ),
        ),
      ],
    );
  }
}
