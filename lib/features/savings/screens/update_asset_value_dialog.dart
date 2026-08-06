import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/primary_button.dart';
import '../providers/savings_provider.dart';

class UpdateAssetValueDialog extends ConsumerStatefulWidget {
  final String accountId;
  final String accountName;
  final double netDeposited;
  final double previousValue;

  const UpdateAssetValueDialog({
    super.key,
    required this.accountId,
    required this.accountName,
    required this.netDeposited,
    required this.previousValue,
  });

  @override
  ConsumerState<UpdateAssetValueDialog> createState() => _UpdateAssetValueDialogState();
}

class _UpdateAssetValueDialogState extends ConsumerState<UpdateAssetValueDialog> {
  final _valueController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.previousValue > 0) {
      _valueController.text = widget.previousValue.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  double get _enteredValue => double.tryParse(_valueController.text) ?? 0.0;

  double get _gainLoss => _enteredValue - widget.netDeposited;

  double get _gainLossPercentage {
    if (widget.netDeposited == 0) return 0.0;
    return (_gainLoss / widget.netDeposited) * 100;
  }

  Future<void> _handleSave() async {
    if (_enteredValue <= 0) return;

    setState(() => _isLoading = true);

    try {
      await ref.read(savingsRepositoryProvider).addValueUpdate(
            accountId: widget.accountId,
            currentValue: _enteredValue,
            updatedAt: DateTime.now(),
          );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Asset value updated ✓'),
          backgroundColor: AppColors.savings,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating value: $e'),
          backgroundColor: AppColors.expense,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gainLoss = _gainLoss;
    final pct = _gainLossPercentage;
    final isProfit = gainLoss >= 0;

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
                      'Update Value: ${widget.accountName}',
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
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Net Invested:', style: TextStyle(fontSize: 13)),
                    Text(
                      CurrencyUtils.formatPKR(widget.netDeposited),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Current Market Value',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _valueController,
                keyboardType: TextInputType.number,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Rs. 0',
                  prefixText: 'Rs. ',
                ),
              ),

              if (_enteredValue > 0) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isProfit
                        ? AppColors.income.withOpacity(0.08)
                        : AppColors.expense.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isProfit
                          ? AppColors.income.withOpacity(0.3)
                          : AppColors.expense.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        isProfit ? 'Estimated Profit' : 'Estimated Loss',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isProfit ? AppColors.income : AppColors.expense,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${isProfit ? "+" : ""}${pct.toStringAsFixed(1)}% (${CurrencyUtils.formatPKR(gainLoss)})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isProfit ? AppColors.income : AppColors.expense,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              PrimaryButton(
                label: 'Save Market Value',
                backgroundColor: AppColors.savings,
                isLoading: _isLoading,
                onPressed: _enteredValue > 0 ? _handleSave : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
