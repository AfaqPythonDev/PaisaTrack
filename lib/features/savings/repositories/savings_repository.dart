import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../../models/asset_value_update_model.dart';
import '../../../models/savings_account_model.dart';
import '../../../models/savings_goal_model.dart';
import '../../../models/savings_transaction_model.dart';

class SavingsRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final _uuid = const Uuid();

  SavingsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  CollectionReference<Map<String, dynamic>> get _accountsRef =>
      _firestore.collection('users').doc(_uid).collection('savingsAccounts');

  CollectionReference<Map<String, dynamic>> get _goalsRef =>
      _firestore.collection('users').doc(_uid).collection('goals');

  // Watch Accounts
  Stream<List<SavingsAccountModel>> watchAccounts({bool includeArchived = false}) {
    if (_uid.isEmpty) return Stream.value([]);
    Query<Map<String, dynamic>> query = _accountsRef.orderBy('createdAt', descending: true);
    if (!includeArchived) {
      query = query.where('archived', isEqualTo: false);
    }
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => SavingsAccountModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  // Create Account
  Future<void> addAccount({
    required SavingsAccountType type,
    required String name,
    double startingBalance = 0.0,
  }) async {
    if (_uid.isEmpty) return;
    final id = _uuid.v4();
    final account = SavingsAccountModel(
      id: id,
      type: type,
      name: name,
      startingBalance: startingBalance,
      createdAt: DateTime.now(),
    );

    await _accountsRef.doc(id).set(account.toMap());
  }

  // Archive Account (soft delete)
  Future<void> archiveAccount(String accountId) async {
    if (_uid.isEmpty) return;
    await _accountsRef.doc(accountId).update({'archived': true});
  }

  // Watch Transactions for an Account
  Stream<List<SavingsTransactionModel>> watchTransactions(String accountId) {
    if (_uid.isEmpty) return Stream.value([]);
    return _accountsRef
        .doc(accountId)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SavingsTransactionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Watch All Transactions Across All Accounts
  Stream<List<SavingsTransactionModel>> watchAllTransactions() {
    if (_uid.isEmpty) return Stream.value([]);
    return _firestore
        .collectionGroup('transactions')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SavingsTransactionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Add Transaction (Deposit / Withdrawal)
  Future<void> addTransaction({
    required String accountId,
    required SavingsTransactionType type,
    required double amount,
    required DateTime date,
    required String note,
  }) async {
    if (_uid.isEmpty) return;
    final id = _uuid.v4();
    final tx = SavingsTransactionModel(
      id: id,
      accountId: accountId,
      type: type,
      amount: amount,
      date: date,
      note: note,
      createdAt: DateTime.now(),
    );

    await _accountsRef.doc(accountId).collection('transactions').doc(id).set(tx.toMap());
  }

  // Watch Asset Value Updates
  Stream<List<AssetValueUpdateModel>> watchValueUpdates(String accountId) {
    if (_uid.isEmpty) return Stream.value([]);
    return _accountsRef
        .doc(accountId)
        .collection('valueUpdates')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AssetValueUpdateModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Add Asset Value Update
  Future<void> addValueUpdate({
    required String accountId,
    required double currentValue,
    required DateTime updatedAt,
  }) async {
    if (_uid.isEmpty) return;
    final id = _uuid.v4();
    final valUpdate = AssetValueUpdateModel(
      id: id,
      accountId: accountId,
      currentValue: currentValue,
      updatedAt: updatedAt,
    );

    await _accountsRef.doc(accountId).collection('valueUpdates').doc(id).set(valUpdate.toMap());
  }

  // Watch Goals
  Stream<List<SavingsGoalModel>> watchGoals() {
    if (_uid.isEmpty) return Stream.value([]);
    return _goalsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SavingsGoalModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Add Goal
  Future<void> addGoal({
    required String goalName,
    required double targetAmount,
    required DateTime targetDate,
    String? accountId,
    double manualProgress = 0.0,
  }) async {
    if (_uid.isEmpty) return;
    final id = _uuid.v4();
    final goal = SavingsGoalModel(
      id: id,
      goalName: goalName,
      targetAmount: targetAmount,
      targetDate: targetDate,
      accountId: accountId,
      manualProgress: manualProgress,
      createdAt: DateTime.now(),
    );

    await _goalsRef.doc(id).set(goal.toMap());
  }

  // Update Goal Manual Progress
  Future<void> addGoalProgress(String goalId, double addAmount) async {
    if (_uid.isEmpty) return;
    await _goalsRef.doc(goalId).update({
      'manualProgress': FieldValue.increment(addAmount),
    });
  }

  // Delete Goal
  Future<void> deleteGoal(String goalId) async {
    if (_uid.isEmpty) return;
    await _goalsRef.doc(goalId).delete();
  }
}
