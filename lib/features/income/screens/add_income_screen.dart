import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/amount_keypad.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/income_model.dart';
import '../providers/income_provider.dart';

class AddIncomeScreen extends ConsumerStatefulWidget {
  final IncomeModel? initialIncome;

  const AddIncomeScreen({super.key, this.initialIncome});

  @override
  ConsumerState<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends ConsumerState<AddIncomeScreen> {
  String _amountStr = '';
  CategoryItem? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  final _noteController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialIncome != null) {
      final inc = widget.initialIncome!;
      _amountStr = inc.amount.toStringAsFixed(inc.amount % 1 == 0 ? 0 : 2);
      _selectedCategory = AppCategories.getIncomeCategory(inc.categoryId);
      _selectedDate = inc.date;
      _noteController.text = inc.note;
    } else {
      _selectedCategory = AppCategories.incomeCategories.first;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _amount => double.tryParse(_amountStr) ?? 0.0;

  bool get _isValid => _amount > 0 && _selectedCategory != null;

  Future<void> _handleSave() async {
    if (!_isValid) return;
    setState(() => _isLoading = true);

    try {
      final repo = ref.read(incomeRepositoryProvider);
      if (widget.initialIncome != null) {
        final updated = IncomeModel(
          id: widget.initialIncome!.id,
          amount: _amount,
          categoryId: _selectedCategory!.id,
          note: _noteController.text.trim(),
          date: _selectedDate,
          createdAt: widget.initialIncome!.createdAt,
        );
        await repo.updateIncome(updated);
      } else {
        await repo.addIncome(
          amount: _amount,
          categoryId: _selectedCategory!.id,
          note: _noteController.text.trim(),
          date: _selectedDate,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Income saved ✓'),
          backgroundColor: AppColors.income,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving income: $e'),
          backgroundColor: AppColors.expense,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
            colorScheme: const ColorScheme.light(
              primary: AppColors.income,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final isEditing = widget.initialIncome != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Income' : 'Add Income',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Display Amount
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                color: Colors.white,
                child: Column(
                  children: [
                    const Text(
                      'ENTER AMOUNT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _amountStr.isEmpty
                          ? 'Rs. 0'
                          : CurrencyUtils.formatPKR(_amount),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: AppColors.income,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.divider),

              // Keypad
              AmountKeypad(
                value: _amountStr,
                onChanged: (val) => setState(() => _amountStr = val),
              ),

              const SizedBox(height: 16),

              // Category Selection Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'INCOME CATEGORY',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.5,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: AppCategories.incomeCategories.length,
                      itemBuilder: (context, index) {
                        final cat = AppCategories.incomeCategories[index];
                        final isSelected = _selectedCategory?.id == cat.id;

                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedCategory = cat);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.income : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppColors.income : AppColors.divider,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.income.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    cat.name,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected ? Colors.white : AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // Date Selection Chips
                    const Text(
                      'DATE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Today')),
                            selected: _isSameDay(_selectedDate, today),
                            selectedColor: AppColors.income,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: _isSameDay(_selectedDate, today)
                                  ? AppColors.income
                                  : AppColors.divider,
                            ),
                            labelStyle: TextStyle(
                              color: _isSameDay(_selectedDate, today)
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) => setState(() => _selectedDate = today),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Yesterday')),
                            selected: _isSameDay(_selectedDate, yesterday),
                            selectedColor: AppColors.income,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: _isSameDay(_selectedDate, yesterday)
                                  ? AppColors.income
                                  : AppColors.divider,
                            ),
                            labelStyle: TextStyle(
                              color: _isSameDay(_selectedDate, yesterday)
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) => setState(() => _selectedDate = yesterday),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: Center(
                              child: Text(
                                _isSameDay(_selectedDate, today) || _isSameDay(_selectedDate, yesterday)
                                    ? 'Pick Date'
                                    : DateFormat('d MMM').format(_selectedDate),
                              ),
                            ),
                            selected: !_isSameDay(_selectedDate, today) && !_isSameDay(_selectedDate, yesterday),
                            selectedColor: AppColors.income,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: !_isSameDay(_selectedDate, today) && !_isSameDay(_selectedDate, yesterday)
                                  ? AppColors.income
                                  : AppColors.divider,
                            ),
                            labelStyle: TextStyle(
                              color: !_isSameDay(_selectedDate, today) && !_isSameDay(_selectedDate, yesterday)
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) => _pickDate(),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Optional Note Input
                    const Text(
                      'NOTE (OPTIONAL)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Monthly stipend',
                        prefixIcon: Icon(Icons.notes_rounded, color: AppColors.textSecondary),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Save Button
                    PrimaryButton(
                      label: isEditing ? 'Update Income' : 'Save Income',
                      backgroundColor: AppColors.income,
                      isLoading: _isLoading,
                      onPressed: _isValid ? _handleSave : null,
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
