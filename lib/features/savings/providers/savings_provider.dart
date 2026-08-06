import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/asset_value_update_model.dart';
import '../../../models/savings_account_model.dart';
import '../../../models/savings_goal_model.dart';
import '../../../models/savings_transaction_model.dart';
import '../repositories/savings_repository.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  return SavingsRepository();
});

final savingsAccountsProvider = StreamProvider<List<SavingsAccountModel>>((ref) {
  final repo = ref.watch(savingsRepositoryProvider);
  return repo.watchAccounts();
});

final accountTransactionsProvider =
    StreamProvider.family<List<SavingsTransactionModel>, String>((ref, accountId) {
  final repo = ref.watch(savingsRepositoryProvider);
  return repo.watchTransactions(accountId);
});

final accountValueUpdatesProvider =
    StreamProvider.family<List<AssetValueUpdateModel>, String>((ref, accountId) {
  final repo = ref.watch(savingsRepositoryProvider);
  return repo.watchValueUpdates(accountId);
});

final savingsGoalsProvider = StreamProvider<List<SavingsGoalModel>>((ref) {
  final repo = ref.watch(savingsRepositoryProvider);
  return repo.watchGoals();
});

final allSavingsTransactionsProvider = StreamProvider<List<SavingsTransactionModel>>((ref) {
  final repo = ref.watch(savingsRepositoryProvider);
  return repo.watchAllTransactions();
});

final monthSavingsContributionProvider =
    StreamProvider.family<double, DateTime>((ref, month) {
  final allTxAsync = ref.watch(allSavingsTransactionsProvider);
  return allTxAsync.when(
    data: (txs) {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

      final monthTxs = txs.where((t) =>
          t.date.isAfter(startOfMonth.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(endOfMonth));

      double deposits = 0.0;
      double withdrawals = 0.0;

      for (final t in monthTxs) {
        if (t.type == SavingsTransactionType.deposit) {
          deposits += t.amount;
        } else {
          withdrawals += t.amount;
        }
      }

      return deposits - withdrawals;
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});
