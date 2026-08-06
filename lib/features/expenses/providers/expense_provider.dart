import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/expense_model.dart';
import '../repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository();
});

final allExpensesProvider = StreamProvider<List<ExpenseModel>>((ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  return repo.watchAllExpenses();
});

final monthExpensesProvider =
    StreamProvider.family<List<ExpenseModel>, DateTime>((ref, month) {
  final repo = ref.watch(expenseRepositoryProvider);
  final normalizedMonth = DateTime(month.year, month.month);
  return repo.watchExpensesForMonth(normalizedMonth);
});

final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());
