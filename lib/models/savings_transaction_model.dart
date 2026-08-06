import 'package:cloud_firestore/cloud_firestore.dart';

enum SavingsTransactionType { deposit, withdrawal }

class SavingsTransactionModel {
  final String id;
  final String accountId;
  final SavingsTransactionType type;
  final double amount;
  final DateTime date;
  final String note;
  final DateTime createdAt;

  SavingsTransactionModel({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.date,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'accountId': accountId,
      'type': type.name,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'note': note,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SavingsTransactionModel.fromMap(Map<String, dynamic> map, String docId) {
    final typeStr = map['type'] as String? ?? 'deposit';
    final typeEnum = typeStr == 'withdrawal'
        ? SavingsTransactionType.withdrawal
        : SavingsTransactionType.deposit;

    return SavingsTransactionModel(
      id: docId,
      accountId: map['accountId'] as String? ?? '',
      type: typeEnum,
      amount: (map['amount'] as num).toDouble(),
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: map['note'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
