import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../../models/expense_model.dart';

class ExpenseRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final _uuid = const Uuid();

  ExpenseRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance {
    try {
      _firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (_) {}
  }

  String get _uid => _auth.currentUser?.uid ?? '';

  CollectionReference<Map<String, dynamic>> get _expensesRef =>
      _firestore.collection('users').doc(_uid).collection('expenses');

  Stream<List<ExpenseModel>> watchAllExpenses() {
    if (_uid.isEmpty) return Stream.value([]);
    return _expensesRef
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExpenseModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ExpenseModel>> watchExpensesForMonth(DateTime month) {
    if (_uid.isEmpty) return Stream.value([]);
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    return _expensesRef
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExpenseModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addExpense({
    required double amount,
    required String categoryId,
    required String subcategory,
    required String note,
    required DateTime date,
  }) async {
    if (_uid.isEmpty) return;
    final id = _uuid.v4();
    final expense = ExpenseModel(
      id: id,
      amount: amount,
      categoryId: categoryId,
      subcategory: subcategory,
      note: note,
      date: date,
      createdAt: DateTime.now(),
    );

    await _expensesRef.doc(id).set(expense.toMap());
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    if (_uid.isEmpty) return;
    await _expensesRef.doc(expense.id).update(expense.toMap());
  }

  Future<void> deleteExpense(String id) async {
    if (_uid.isEmpty) return;
    await _expensesRef.doc(id).delete();
  }
}
