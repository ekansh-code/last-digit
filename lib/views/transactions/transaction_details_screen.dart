import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/wallet_controller.dart';
import '../../controllers/match_controller.dart';
import '../../models/wallet_transaction_model.dart';
import '../../services/firestore_service.dart';

/// Transaction Details Screen
/// Shows detailed information about a transaction
class TransactionDetailsScreen extends StatelessWidget {
  final String transactionId;

  TransactionDetailsScreen({super.key, required this.transactionId});

  final WalletController _walletController = Get.find<WalletController>();
  final MatchController _matchController = Get.find<MatchController>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  @override
  Widget build(BuildContext context) {
    // Find transaction
    final transaction = _walletController.transactions.firstWhereOrNull(
      (t) => t.id == transactionId,
    );

    if (transaction == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Transaction Details'),
        ),
        body: const Center(
          child: Text('Transaction not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transaction Type Card
            _buildTypeCard(transaction),
            const SizedBox(height: 16),
            
            // Amount Card
            _buildAmountCard(transaction),
            const SizedBox(height: 16),
            
            // Description Card
            _buildDescriptionCard(transaction),
            const SizedBox(height: 16),
            
            // Date & Time Card
            _buildDateTimeCard(transaction),
            const SizedBox(height: 16),
            
            // Match & Contest Info (if available)
            if (transaction.matchId != null || transaction.contestId != null) ...[
              _buildMatchContestCard(transaction),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard(WalletTransactionModel transaction) {
    final isCredit = transaction.type.toUpperCase() == 'CREDIT';
    final color = isCredit ? Colors.green : Colors.red;
    final icon = isCredit ? Icons.add_circle : Icons.remove_circle;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: color, width: 2),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transaction Type',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.type.toUpperCase(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountCard(WalletTransactionModel transaction) {
    final isCredit = transaction.type.toUpperCase() == 'CREDIT';
    final color = isCredit ? Colors.green : Colors.red;
    final prefix = isCredit ? '+' : '-';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Amount',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$prefix₹${transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard(WalletTransactionModel transaction) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              transaction.description,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeCard(WalletTransactionModel transaction) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  'Date & Time',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('EEEE, MMMM dd, yyyy').format(transaction.createdAt),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('hh:mm:ss a').format(transaction.createdAt),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchContestCard(WalletTransactionModel transaction) {
    return FutureBuilder<Map<String, String?>>(
      future: _getMatchContestInfo(transaction),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final info = snapshot.data!;
        final matchName = info['matchName'];
        final contestId = info['contestId'];

        if (matchName == null && contestId == null) {
          return const SizedBox.shrink();
        }

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Related Information',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 12),
                if (matchName != null) ...[
                  Row(
                    children: [
                      Icon(Icons.sports_cricket, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          matchName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (contestId != null) ...[
                  Row(
                    children: [
                      Icon(Icons.emoji_events, size: 16, color: Colors.purple),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Contest ID: ${contestId.substring(0, 8).toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Map<String, String?>> _getMatchContestInfo(
      WalletTransactionModel transaction) async {
    String? matchName;
    String? contestId;

    if (transaction.matchId != null) {
      final match = _matchController.getMatchById(transaction.matchId!);
      if (match != null) {
        matchName = match.matchName.isNotEmpty
            ? match.matchName
            : '${match.team1} vs ${match.team2}';
      } else {
        // Try to fetch from Firestore
        final matchData = await _firestoreService.getMatch(transaction.matchId!);
        if (matchData != null) {
          matchName = matchData.matchName.isNotEmpty
              ? matchData.matchName
              : '${matchData.team1} vs ${matchData.team2}';
        }
      }
    }

    if (transaction.contestId != null) {
      contestId = transaction.contestId;
    }

    return {
      'matchName': matchName,
      'contestId': contestId,
    };
  }
}

