import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/expense_model.dart';
import '../../../models/income_model.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../income/providers/income_provider.dart';

enum SavingsMode {
  monthly,
  yearly,
}

final savingsModeProvider = StateProvider<SavingsMode>((ref) => SavingsMode.monthly);

final savingsDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final yearlyExpensesProvider =
    StreamProvider.family<List<ExpenseModel>, int>((ref, year) {
  final repo = ref.watch(expenseRepositoryProvider);
  return repo.watchAllExpenses().map(
        (expenses) => expenses.where((e) => e.date.year == year).toList(),
      );
});

final yearlyIncomesProvider =
    StreamProvider.family<List<IncomeModel>, int>((ref, year) {
  final repo = ref.watch(incomeRepositoryProvider);
  return repo.watchAllIncomes().map(
        (incomes) => incomes.where((i) => i.date.year == year).toList(),
      );
});
