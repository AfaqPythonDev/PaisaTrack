import 'package:cloud_firestore/cloud_firestore.dart';

class AssetValueUpdateModel {
  final String id;
  final String accountId;
  final double currentValue;
  final DateTime updatedAt;

  AssetValueUpdateModel({
    required this.id,
    required this.accountId,
    required this.currentValue,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'accountId': accountId,
      'currentValue': currentValue,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory AssetValueUpdateModel.fromMap(Map<String, dynamic> map, String docId) {
    return AssetValueUpdateModel(
      id: docId,
      accountId: map['accountId'] as String? ?? '',
      currentValue: (map['currentValue'] as num).toDouble(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
