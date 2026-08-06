import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../../models/income_model.dart';

class IncomeRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final _uuid = const Uuid();

  IncomeRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  CollectionReference<Map<String, dynamic>> get _incomesRef =>
      _firestore.collection('users').doc(_uid).collection('incomes');

  Stream<List<IncomeModel>> watchAllIncomes() {
    if (_uid.isEmpty) return Stream.value([]);
    return _incomesRef
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IncomeModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<IncomeModel>> watchIncomesForMonth(DateTime month) {
    if (_uid.isEmpty) return Stream.value([]);
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    return _incomesRef
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IncomeModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addIncome({
    required double amount,
    required String categoryId,
    required String note,
    required DateTime date,
  }) async {
    if (_uid.isEmpty) return;
    final id = _uuid.v4();
    final income = IncomeModel(
      id: id,
      amount: amount,
      categoryId: categoryId,
      note: note,
      date: date,
      createdAt: DateTime.now(),
    );

    await _incomesRef.doc(id).set(income.toMap());
  }

  Future<void> updateIncome(IncomeModel income) async {
    if (_uid.isEmpty) return;
    await _incomesRef.doc(income.id).update(income.toMap());
  }

  Future<void> deleteIncome(String id) async {
    if (_uid.isEmpty) return;
    await _incomesRef.doc(id).delete();
  }
}
