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
  final String? matchName; // Match name for display
  final double? openingBalance; // Balance before transaction
  final double? closingBalance; // Balance after transaction
  final String? reason; // Reason for transaction
  final DateTime createdAt;

  WalletTransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    this.contestId,
    this.matchId,
    this.matchName,
    this.openingBalance,
    this.closingBalance,
    this.reason,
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
      'matchName': matchName,
      'openingBalance': openingBalance,
      'closingBalance': closingBalance,
      'reason': reason,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WalletTransactionModel.fromMap(Map<String, dynamic> map) {
    // Handle both uppercase and lowercase type for backward compatibility
    String type = map['type'] ?? 'DEBIT';
    if (type.isNotEmpty) {
      type = type.toUpperCase();
    }
    
    return WalletTransactionModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      type: type,
      amount: (map['amount'] ?? 0.0).toDouble(),
      description: map['description'] ?? '',
      contestId: map['contestId'],
      matchId: map['matchId'],
      matchName: map['matchName'],
      openingBalance: map['openingBalance'] != null ? (map['openingBalance'] as num).toDouble() : null,
      closingBalance: map['closingBalance'] != null ? (map['closingBalance'] as num).toDouble() : null,
      reason: map['reason'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}

