import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../models/savings_account_model.dart';
import '../../../models/savings_transaction_model.dart';
import '../providers/savings_provider.dart';
import 'add_savings_transaction_dialog.dart';
import 'update_asset_value_dialog.dart';

class AccountDetailScreen extends ConsumerWidget {
  final SavingsAccountModel account;

  const AccountDetailScreen({super.key, required this.account});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txsAsync = ref.watch(accountTransactionsProvider(account.id));
    final valueUpdatesAsync = ref.watch(accountValueUpdatesProvider(account.id));

    final txs = txsAsync.asData?.value ?? [];
    final valueUpdates = valueUpdatesAsync.asData?.value ?? [];

    double deposits = 0.0;
    double withdrawals = 0.0;

    for (final t in txs) {
      if (t.type == SavingsTransactionType.deposit) {
        deposits += t.amount;
      } else {
        withdrawals += t.amount;
      }
    }

    final netDeposited = account.startingBalance + deposits - withdrawals;
    final latestVal = valueUpdates.isNotEmpty ? valueUpdates.first.currentValue : 0.0;
    final currentBalance = (account.type.isFluctuating && latestVal > 0) ? latestVal : netDeposited;
    final isNegative = currentBalance < 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Text(account.type.iconEmoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Flexible(child: Text(account.name, style: const TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (val) {
              if (val == 'archive') {
                ConfirmDialog.show(
                  context,
                  title: 'Archive Account?',
                  message:
                      'Archiving will hide "${account.name}" from active totals without deleting its transaction history. Continue?',
                  confirmText: 'Archive',
                  confirmColor: AppColors.expense,
                  onConfirm: () {
                    ref.read(savingsRepositoryProvider).archiveAccount(account.id);
                    Navigator.of(context).pop();
                  },
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'archive',
                child: Row(
                  children: [
                    Icon(Icons.archive_outlined, color: AppColors.expense, size: 20),
                    SizedBox(width: 8),
                    Text('Archive Account'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Account Balance Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                children: [
                  Text(
                    account.type.displayName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyUtils.formatPKR(currentBalance),
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: isNegative ? AppColors.expense : AppColors.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.savings,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AddSavingsTransactionDialog(
                              accountId: account.id,
                              accountName: account.name,
                              currentBalance: currentBalance,
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('Add Transaction'),
                      ),
                      if (account.type.isFluctuating) ...[
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.savings),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => UpdateAssetValueDialog(
                                accountId: account.id,
                                accountName: account.name,
                                netDeposited: netDeposited,
                                previousValue: currentBalance,
                              ),
                            );
                          },
                          icon: const Icon(Icons.show_chart_rounded, size: 18, color: AppColors.savings),
                          label: const Text('Update Value', style: TextStyle(color: AppColors.savings)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Transactions History List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Transaction History',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (txs.isEmpty)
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
                          'No transactions recorded yet',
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
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: txs.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (context, index) {
                          final tx = txs[index];
                          final isDeposit = tx.type == SavingsTransactionType.deposit;
                          final formattedDate = DateFormat('d MMM yyyy, h:mm a').format(tx.date);

                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDeposit
                                    ? AppColors.income.withOpacity(0.1)
                                    : AppColors.expense.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isDeposit ? Icons.south_west_rounded : Icons.north_east_rounded,
                                color: isDeposit ? AppColors.income : AppColors.expense,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              isDeposit ? 'Deposit' : 'Withdrawal',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            subtitle: Text(
                              tx.note.isNotEmpty ? '${tx.note} • $formattedDate' : formattedDate,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                            trailing: Text(
                              isDeposit
                                  ? CurrencyUtils.formatSignedPKR(tx.amount)
                                  : CurrencyUtils.formatPKR(-tx.amount),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isDeposit ? AppColors.income : AppColors.expense,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          );
                        },
                      ),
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
