import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/savings_transaction_model.dart';
import '../providers/savings_provider.dart';

class AddSavingsTransactionDialog extends ConsumerStatefulWidget {
  final String accountId;
  final String accountName;
  final double currentBalance;

  const AddSavingsTransactionDialog({
    super.key,
    required this.accountId,
    required this.accountName,
    required this.currentBalance,
  });

  @override
  ConsumerState<AddSavingsTransactionDialog> createState() =>
      _AddSavingsTransactionDialogState();
}

class _AddSavingsTransactionDialogState
    extends ConsumerState<AddSavingsTransactionDialog> {
  SavingsTransactionType _type = SavingsTransactionType.deposit;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _date = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0) return;

    // Check for overdraw warning if withdrawal > balance
    if (_type == SavingsTransactionType.withdrawal && amount > widget.currentBalance) {
      final confirmed = await ConfirmDialog.show(
        context,
        title: 'Overdraw Warning ⚠️',
        message:
            'This withdrawal (${CurrencyUtils.formatPKR(amount)}) is more than the current account balance (${CurrencyUtils.formatPKR(widget.currentBalance)}). Continue anyway?',
        confirmText: 'Continue',
        cancelText: 'Cancel',
        confirmColor: AppColors.expense,
        onConfirm: () {},
      );

      if (confirmed != true) return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(savingsRepositoryProvider).addTransaction(
            accountId: widget.accountId,
            type: _type,
            amount: amount,
            date: _date,
            note: _noteController.text.trim(),
          );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_type == SavingsTransactionType.deposit ? "Deposit" : "Withdrawal"} saved ✓',
          ),
          backgroundColor:
              _type == SavingsTransactionType.deposit ? AppColors.income : AppColors.expense,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving transaction: $e'),
          backgroundColor: AppColors.expense,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Transaction: ${widget.accountName}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Deposit vs Withdrawal Segmented Toggle
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = SavingsTransactionType.deposit),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: _type == SavingsTransactionType.deposit
                                ? AppColors.income
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '➕ Deposit',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _type == SavingsTransactionType.deposit
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = SavingsTransactionType.withdrawal),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: _type == SavingsTransactionType.withdrawal
                                ? AppColors.expense
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '➖ Withdrawal',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _type == SavingsTransactionType.withdrawal
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Amount',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rs. 0',
                  prefixText: 'Rs. ',
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Note (Optional)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Salary savings / Gold sale',
                ),
              ),

              const SizedBox(height: 24),

              PrimaryButton(
                label: _type == SavingsTransactionType.deposit ? 'Save Deposit' : 'Save Withdrawal',
                backgroundColor:
                    _type == SavingsTransactionType.deposit ? AppColors.income : AppColors.expense,
                isLoading: _isLoading,
                onPressed: _handleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
