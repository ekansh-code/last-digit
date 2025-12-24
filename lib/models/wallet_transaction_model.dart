/// Wallet Transaction Model
/// Represents a wallet transaction (credit/debit)
class WalletTransactionModel {
  final String id;
  final String userId;
  final String type; // 'credit' or 'debit'
  final double amount;
  final String description;
  final String? contestId; // If transaction is related to contest
  final String? matchId; // If transaction is related to match
  final DateTime createdAt;

  WalletTransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    this.contestId,
    this.matchId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'amount': amount,
      'description': description,
      'contestId': contestId,
      'matchId': matchId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WalletTransactionModel.fromMap(Map<String, dynamic> map) {
    return WalletTransactionModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      type: map['type'] ?? 'debit',
      amount: (map['amount'] ?? 0.0).toDouble(),
      description: map['description'] ?? '',
      contestId: map['contestId'],
      matchId: map['matchId'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}

