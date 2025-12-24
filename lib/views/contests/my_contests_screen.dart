import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/contest_controller.dart';
import '../../controllers/match_controller.dart';
import '../../models/contest_participant_model.dart';
import '../../models/contest_model.dart';
import '../../models/match_model.dart';
import '../../services/firestore_service.dart';

/// My Contests Screen
/// Shows all contests joined by the user
class MyContestsScreen extends StatefulWidget {
  MyContestsScreen({super.key});

  @override
  State<MyContestsScreen> createState() => _MyContestsScreenState();
}

class _MyContestsScreenState extends State<MyContestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final ContestController _contestController = Get.find<ContestController>();
  final MatchController _matchController = Get.find<MatchController>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Ensure matches are loaded for filtering
    _matchController.loadMatches();
    // Load user contests
    _contestController.loadUserContests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Contests'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Active', icon: Icon(Icons.emoji_events)),
              Tab(text: 'Completed', icon: Icon(Icons.check_circle)),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildActiveContestsTab(),
            _buildCompletedContestsTab(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 1,
          onTap: (index) {
            if (index == 0) {
              Get.offAllNamed('/home');
            } else if (index == 2) {
              Get.toNamed('/profile');
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.emoji_events),
              label: 'My Contests',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveContestsTab() {
    return Obx(() {
      final allParticipants = _contestController.userContests;
      
      // Filter active contests (not completed)
      final activeParticipants = allParticipants.where((participant) {
        final match = _matchController.getMatchById(participant.matchId);
        return match?.status != 'completed';
      }).toList();

      if (activeParticipants.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_events, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No active contests',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: activeParticipants.length,
        itemBuilder: (context, index) {
          final participant = activeParticipants[index];
          return _buildContestCard(participant, isActive: true);
        },
      );
    });
  }

  Widget _buildCompletedContestsTab() {
    return Obx(() {
      final allParticipants = _contestController.userContests;
      
      // Filter completed contests
      final completedParticipants = allParticipants.where((participant) {
        final match = _matchController.getMatchById(participant.matchId);
        return match?.status == 'completed';
      }).toList();

      if (completedParticipants.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No completed contests yet',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: completedParticipants.length,
        itemBuilder: (context, index) {
          final participant = completedParticipants[index];
          return _buildContestCard(participant, isActive: false);
        },
      );
    });
  }

  Widget _buildContestCard(ContestParticipantModel participant, {required bool isActive}) {
    // Get match details
    final match = _matchController.getMatchById(participant.matchId);

    return FutureBuilder<ContestModel?>(
      future: _firestoreService.getContest(participant.contestId),
      builder: (context, contestSnapshot) {
        final contest = contestSnapshot.data;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Match Name & Teams Banner (Prominent)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.sports_cricket, size: 18, color: Colors.blue[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              match != null
                                  ? (match.matchName.isNotEmpty
                                      ? match.matchName
                                      : 'Match')
                                  : 'Match',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (match != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                match.team1,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue[800],
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                'VS',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[600],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                match.team2,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue[800],
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        const SizedBox(height: 4),
                        Text(
                          _matchController.getMatchNameById(participant.matchId) ?? 
                          'Match ${participant.matchId.substring(0, 8)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Contest ID and Status Badge
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Contest ID: ${participant.contestId.substring(0, 8).toUpperCase()}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Status Badge (Active) or Result Badge (Completed)
                    if (isActive) ...[
                      _buildContestStatusBadge(match, contest),
                    ] else ...[
                      _buildResultBadge(participant.result),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // Selected Digit & Inning - Wrap for small screens
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.numbers, size: 16, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            'Digit: ${participant.selectedDigit}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.sports_cricket,
                              size: 16, color: Colors.purple),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${participant.selectedInning}${_getOrdinal(participant.selectedInning)} Inning',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Entry Fee (for Active) or Result Details (for Completed)
                if (isActive && contest != null) ...[
                  Row(
                    children: [
                      Icon(Icons.account_balance_wallet, size: 16, color: Colors.orange[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Entry Fee: ₹${contest.entryFee.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange[900],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ] else if (!isActive) ...[
                  // Show result details for completed contests
                  // Inning Score & Winning Digit
                  if (participant.inningScore != null && participant.winningDigit != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.sports_cricket, size: 16, color: Colors.grey[700]),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${participant.selectedInning}${_getOrdinal(participant.selectedInning)} Inning Score:',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${participant.inningScore}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.star, size: 16, color: Colors.amber[700]),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Winning Digit:',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.amber, width: 2),
                                ),
                                child: Text(
                                  '${participant.winningDigit}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber[900],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Result Badge
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getResultColor(participant.result).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _getResultColor(participant.result).withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getResultIcon(participant.result),
                          size: 24,
                          color: _getResultColor(participant.result),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          participant.result == 'won'
                              ? 'YOU WON! 🎉'
                              : participant.result == 'lost'
                                  ? 'YOU LOST'
                                  : 'RESULT PENDING',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getResultColor(participant.result),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                // Joined Date
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'Joined: ${DateFormat('MMM dd, yyyy • hh:mm a').format(participant.joinedAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContestStatusBadge(MatchModel? match, ContestModel? contest) {
    // Determine status: Live if match is live, otherwise Joined
    String statusText;
    Color statusColor;
    IconData statusIcon;
    
    if (match?.status == 'live') {
      statusText = 'LIVE';
      statusColor = Colors.green;
      statusIcon = Icons.live_tv;
    } else {
      statusText = 'JOINED';
      statusColor = Colors.blue;
      statusIcon = Icons.check_circle;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBadge(String result) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: _getResultColor(result),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getResultIcon(result), size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            result.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getResultColor(String result) {
    switch (result.toLowerCase()) {
      case 'won':
        return Colors.green;
      case 'lost':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getResultIcon(String result) {
    switch (result.toLowerCase()) {
      case 'won':
        return Icons.check_circle;
      case 'lost':
        return Icons.cancel;
      default:
        return Icons.pending;
    }
  }

  String _getOrdinal(int number) {
    if (number == 1) return 'st';
    if (number == 2) return 'nd';
    if (number == 3) return 'rd';
    return 'th';
  }
}

