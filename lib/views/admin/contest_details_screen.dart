import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/contest_controller.dart';
import '../../controllers/match_controller.dart';
import '../../models/contest_model.dart';
import '../../models/contest_participant_model.dart';
import '../../services/firestore_service.dart';

/// Contest Details Screen (Admin)
/// Shows contest information and participants list
class ContestDetailsScreen extends StatelessWidget {
  final String contestId;

  ContestDetailsScreen({super.key, required this.contestId});

  final ContestController _contestController = Get.find<ContestController>();
  final MatchController _matchController = Get.find<MatchController>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  @override
  Widget build(BuildContext context) {
    // Load contest and participants
    _loadContestData();

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Contest Details'),
        ),
        body: Obx(() {
          final contest = _contestController.selectedContest.value;
          
          if (contest == null || contest.id != contestId) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Contest Info Card
              _buildContestInfoCard(contest),
              const SizedBox(height: 16),
              
              // Participants Section
              const Text(
                'Participants',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              
              // Participants List
              Obx(() {
                final participants = _contestController.participants;
                if (participants.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          'No participants yet',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: participants.length,
                  itemBuilder: (context, index) {
                    final participant = participants[index];
                    return _buildParticipantCard(participant);
                  },
                );
              }),
            ],
          ),
        );
      }),
      ),
    );
  }

  void _loadContestData() {
    // Find contest from all contests
    final contest = _contestController.allContests.firstWhereOrNull(
      (c) => c.id == contestId,
    );
    
    if (contest != null) {
      _contestController.selectContest(contest);
    } else {
      // If not found, try to load from Firestore
      _firestoreService.getContest(contestId).then((contest) {
        if (contest != null) {
          _contestController.selectContest(contest);
        }
      });
    }
  }

  Widget _buildContestInfoCard(ContestModel contest) {
    // Get match details
    final match = _matchController.getMatchById(contest.matchId);
    final matchName = match != null
        ? (match.matchName.isNotEmpty
            ? match.matchName
            : '${match.team1} vs ${match.team2}')
        : _matchController.getMatchNameById(contest.matchId) ?? 'Match ${contest.matchId.substring(0, 8)}';

    // Status configuration
    Color statusColor;
    Color statusBgColor;
    String statusText;
    
    switch (contest.status.toLowerCase()) {
      case 'open':
        statusColor = Colors.green;
        statusBgColor = Colors.green.shade50;
        statusText = 'OPEN';
        break;
      case 'closed':
        statusColor = Colors.orange;
        statusBgColor = Colors.orange.shade50;
        statusText = 'CLOSED';
        break;
      case 'completed':
        statusColor = Colors.grey;
        statusBgColor = Colors.grey.shade50;
        statusText = 'COMPLETED';
        break;
      case 'full':
        statusColor = Colors.red;
        statusBgColor = Colors.red.shade50;
        statusText = 'FULL';
        break;
      default:
        statusColor = Colors.blue;
        statusBgColor = Colors.blue.shade50;
        statusText = contest.status.toUpperCase();
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contest ID
            Row(
              children: [
                const Text(
                  'Contest ID:',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  contest.id.substring(0, 8).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor, width: 1.5),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Match Name
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.sports_cricket, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        matchName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[900],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Contest Details Grid
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.account_balance_wallet,
                    label: 'Entry Fee',
                    value: '₹${contest.entryFee.toStringAsFixed(0)}',
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.people,
                    label: 'Participants',
                    value: '${contest.selectedDigits.length}/${contest.totalSlots}',
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.numbers,
                    label: 'Available Digits',
                    value: '${contest.availableDigits.length}',
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.calendar_today,
                    label: 'Created',
                    value: DateFormat('MMM dd, yyyy').format(contest.createdAt),
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantCard(ContestParticipantModel participant) {
    return FutureBuilder<Map<String, String?>>(
      future: _getUserInfo(participant.userId),
      builder: (context, snapshot) {
        final userInfo = snapshot.data ?? {};
        final userName = userInfo['name'] ?? 'Unknown User';
        final userEmail = userInfo['email'] ?? 'No email';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Digit Badge
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.purple, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      '${participant.selectedDigit}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userEmail,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                // Inning Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Text(
                    '${participant.selectedInning}${_getOrdinal(participant.selectedInning)} Inning',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Map<String, String?>> _getUserInfo(String userId) async {
    try {
      // Get user from Firestore
      final user = await _firestoreService.getUser(userId);
      
      // Note: Email is not stored in UserModel, so we'll show user ID or name
      // In production, you might want to add email field to UserModel
      
      return {
        'name': user?.name ?? 'Unknown User',
        'email': user?.phoneNumber ?? 'User ID: ${userId.substring(0, 8)}',
      };
    } catch (e) {
      return {
        'name': 'Unknown User',
        'email': 'User ID: ${userId.substring(0, 8)}',
      };
    }
  }

  String _getOrdinal(int number) {
    if (number == 1) return 'st';
    if (number == 2) return 'nd';
    if (number == 3) return 'rd';
    return 'th';
  }
}

