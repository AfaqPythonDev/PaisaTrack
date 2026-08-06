import 'package:cloud_firestore/cloud_firestore.dart';

enum SavingsAccountType {
  bank,
  fixedDeposit,
  stocks,
  mutualFunds,
  crypto,
  committee,
  gold,
  emergencyFund,
  retirement,
  other,
}

extension SavingsAccountTypeX on SavingsAccountType {
  String get displayName {
    switch (this) {
      case SavingsAccountType.bank:
        return 'Bank Savings';
      case SavingsAccountType.fixedDeposit:
        return 'Fixed Deposit';
      case SavingsAccountType.stocks:
        return 'Stocks';
      case SavingsAccountType.mutualFunds:
        return 'Mutual Funds';
      case SavingsAccountType.crypto:
        return 'Crypto';
      case SavingsAccountType.committee:
        return 'Committee (BC)';
      case SavingsAccountType.gold:
        return 'Gold';
      case SavingsAccountType.emergencyFund:
        return 'Emergency Fund';
      case SavingsAccountType.retirement:
        return 'Retirement Fund';
      case SavingsAccountType.other:
        return 'Other';
    }
  }

  String get iconEmoji {
    switch (this) {
      case SavingsAccountType.bank:
        return '🏦';
      case SavingsAccountType.fixedDeposit:
        return '📜';
      case SavingsAccountType.stocks:
        return '📈';
      case SavingsAccountType.mutualFunds:
        return '💹';
      case SavingsAccountType.crypto:
        return '🪙';
      case SavingsAccountType.committee:
        return '👥';
      case SavingsAccountType.gold:
        return '🥇';
      case SavingsAccountType.emergencyFund:
        return '🚨';
      case SavingsAccountType.retirement:
        return '👴';
      case SavingsAccountType.other:
        return '📦';
    }
  }

  bool get isFluctuating {
    return this == SavingsAccountType.stocks ||
        this == SavingsAccountType.crypto ||
        this == SavingsAccountType.gold ||
        this == SavingsAccountType.mutualFunds;
  }
}

class SavingsAccountModel {
  final String id;
  final SavingsAccountType type;
  final String name;
  final double startingBalance;
  final bool archived;
  final DateTime createdAt;

  SavingsAccountModel({
    required this.id,
    required this.type,
    required this.name,
    this.startingBalance = 0.0,
    this.archived = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'name': name,
      'startingBalance': startingBalance,
      'archived': archived,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SavingsAccountModel.fromMap(Map<String, dynamic> map, String docId) {
    final typeStr = map['type'] as String? ?? 'bank';
    final typeEnum = SavingsAccountType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => SavingsAccountType.bank,
    );

    return SavingsAccountModel(
      id: docId,
      type: typeEnum,
      name: map['name'] as String? ?? 'Savings Account',
      startingBalance: (map['startingBalance'] as num?)?.toDouble() ?? 0.0,
      archived: map['archived'] as bool? ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
