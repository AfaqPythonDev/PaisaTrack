import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/income_model.dart';
import '../repositories/income_repository.dart';

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return IncomeRepository();
});

final allIncomesProvider = StreamProvider<List<IncomeModel>>((ref) {
  final repo = ref.watch(incomeRepositoryProvider);
  return repo.watchAllIncomes();
});

final monthIncomesProvider =
    StreamProvider.family<List<IncomeModel>, DateTime>((ref, month) {
  final repo = ref.watch(incomeRepositoryProvider);
  final normalizedMonth = DateTime(month.year, month.month);
  return repo.watchIncomesForMonth(normalizedMonth);
});
