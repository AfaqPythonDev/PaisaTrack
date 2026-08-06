import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/amount_keypad.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/expense_model.dart';
import '../providers/expense_provider.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final ExpenseModel? initialExpense;

  const AddExpenseScreen({super.key, this.initialExpense});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  String _amountStr = '';
  CategoryItem? _selectedCategory;
  String? _selectedSubcategory;
  DateTime _selectedDate = DateTime.now();
  final _noteController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialExpense != null) {
      final exp = widget.initialExpense!;
      _amountStr = exp.amount.toStringAsFixed(exp.amount % 1 == 0 ? 0 : 2);
      _selectedCategory = AppCategories.getExpenseCategory(exp.categoryId);
      _selectedSubcategory = exp.subcategory;
      _selectedDate = exp.date;
      _noteController.text = exp.note;
    } else {
      _selectedCategory = AppCategories.expenseCategories.first;
      _selectedSubcategory = _selectedCategory!.subcategories.first;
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
      final repo = ref.read(expenseRepositoryProvider);
      if (widget.initialExpense != null) {
        final updated = ExpenseModel(
          id: widget.initialExpense!.id,
          amount: _amount,
          categoryId: _selectedCategory!.id,
          subcategory: _selectedSubcategory ?? 'General',
          note: _noteController.text.trim(),
          date: _selectedDate,
          createdAt: widget.initialExpense!.createdAt,
        );
        await repo.updateExpense(updated);
      } else {
        await repo.addExpense(
          amount: _amount,
          categoryId: _selectedCategory!.id,
          subcategory: _selectedSubcategory ?? 'General',
          note: _noteController.text.trim(),
          date: _selectedDate,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expense saved ✓'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving expense: $e'),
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
              primary: AppColors.primary,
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
    final isEditing = widget.initialExpense != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Expense' : 'Add Expense',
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
                        color: AppColors.expense,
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
                      'CATEGORY',
                      style: TextStyle(
                        fontSize: 13,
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
                        crossAxisCount: 3,
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: AppCategories.expenseCategories.length,
                      itemBuilder: (context, index) {
                        final cat = AppCategories.expenseCategories[index];
                        final isSelected = _selectedCategory?.id == cat.id;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = cat;
                              _selectedSubcategory = cat.subcategories.first;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.divider,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(cat.emoji, style: const TextStyle(fontSize: 16)),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    cat.name,
                                    style: TextStyle(
                                      fontSize: 12,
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

                    // Subcategory Chips
                    if (_selectedCategory != null) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'SUB-CATEGORY',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _selectedCategory!.subcategories.map((sub) {
                          final isSubSelected = _selectedSubcategory == sub;
                          return ChoiceChip(
                            label: Text(sub),
                            selected: isSubSelected,
                            selectedColor: AppColors.primary.withOpacity(0.15),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: isSubSelected ? AppColors.primary : AppColors.divider,
                            ),
                            labelStyle: TextStyle(
                              color: isSubSelected ? AppColors.primary : AppColors.textPrimary,
                              fontWeight: isSubSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedSubcategory = sub);
                              }
                            },
                          );
                        }).toList(),
                      ),
                    ],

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
                            selectedColor: AppColors.primary,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: _isSameDay(_selectedDate, today)
                                  ? AppColors.primary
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
                            selectedColor: AppColors.primary,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: _isSameDay(_selectedDate, yesterday)
                                  ? AppColors.primary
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
                            selectedColor: AppColors.primary,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: !_isSameDay(_selectedDate, today) && !_isSameDay(_selectedDate, yesterday)
                                  ? AppColors.primary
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
                        hintText: 'e.g. lunch with friends',
                        prefixIcon: Icon(Icons.notes_rounded, color: AppColors.textSecondary),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Save Button
                    PrimaryButton(
                      label: isEditing ? 'Update Expense' : 'Save Expense',
                      backgroundColor: AppColors.expense,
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
