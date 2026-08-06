import 'package:cloud_firestore/cloud_firestore.dart';

class SavingsGoalModel {
  final String id;
  final String goalName;
  final double targetAmount;
  final DateTime targetDate;
  final String? accountId;
  final double manualProgress;
  final DateTime createdAt;

  SavingsGoalModel({
    required this.id,
    required this.goalName,
    required this.targetAmount,
    required this.targetDate,
    this.accountId,
    this.manualProgress = 0.0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'goalName': goalName,
      'targetAmount': targetAmount,
      'targetDate': Timestamp.fromDate(targetDate),
      'accountId': accountId,
      'manualProgress': manualProgress,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SavingsGoalModel.fromMap(Map<String, dynamic> map, String docId) {
    return SavingsGoalModel(
      id: docId,
      goalName: map['goalName'] as String? ?? 'Savings Goal',
      targetAmount: (map['targetAmount'] as num).toDouble(),
      targetDate: (map['targetDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      accountId: map['accountId'] as String?,
      manualProgress: (map['manualProgress'] as num?)?.toDouble() ?? 0.0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
