import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/contest_controller.dart';
import '../../controllers/match_controller.dart';
import '../../models/contest_model.dart';
import '../contests/digit_selection_screen.dart';

/// Contest List Screen
/// Shows all contests for a selected match
class ContestListScreen extends StatefulWidget {
  final String matchId;

  ContestListScreen({super.key, required this.matchId});

  @override
  State<ContestListScreen> createState() => _ContestListScreenState();
}

class _ContestListScreenState extends State<ContestListScreen> {
  final ContestController _contestController = Get.find<ContestController>();
  final MatchController _matchController = Get.find<MatchController>();
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    // Load contests and matches only once
    if (!_hasLoaded) {
      _matchController.loadMatches();
      _contestController.loadContestsForMatch(widget.matchId);
      _hasLoaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final match = _matchController.getMatchById(widget.matchId);
          return Text(match != null
              ? '${match.team1} vs ${match.team2}'
              : 'Contests');
        }),
      ),
      body: Obx(() {
        if (_contestController.contests.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No contests available',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _contestController.contests.length,
          itemBuilder: (context, index) {
            final contest = _contestController.contests[index];
            return _buildContestCard(contest);
          },
        );
      }),
    );
  }

  Widget _buildContestCard(ContestModel contest) {
    final availableDigits = contest.availableDigits;
    final slotsFilled = contest.selectedDigits.length;
    
    // Get match to check stopTime - use Obx for reactivity
    return Obx(() {
      final match = _matchController.getMatchById(contest.matchId);
      final isStopTimePassed = match?.isStopTimePassed ?? false;
      final isDisabled = contest.isFull || isStopTimePassed;

      return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: isDisabled ? Colors.grey[200] : null,
      child: InkWell(
        onTap: isDisabled
            ? null
            : () {
                _contestController.selectContest(contest);
                Get.to(() => DigitSelectionScreen(
                      contestId: contest.id,
                      matchId: contest.matchId,
                    ));
              },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Match Name (Prominent)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.sports_cricket, size: 18, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        match != null
                            ? (match.matchName.isNotEmpty
                                ? match.matchName
                                : '${match.team1} vs ${match.team2}')
                            : _matchController.getMatchNameById(contest.matchId) ?? 
                               'Match ${contest.matchId.substring(0, 8)}',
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
              const SizedBox(height: 12),
              
              // Contest ID
              Row(
                children: [
                  const Icon(Icons.tag, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Contest ID: ${contest.id.substring(0, 8)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const Spacer(),
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isStopTimePassed
                          ? Colors.red
                          : contest.isFull
                              ? Colors.grey
                              : contest.status == 'open'
                                  ? Colors.green
                                  : Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isStopTimePassed
                          ? 'TIMES UP'
                          : contest.isFull
                              ? 'FULL'
                              : contest.status.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Entry Fee
              Row(
                children: [
                  const Icon(Icons.account_balance_wallet,
                      size: 20, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Entry Fee: ₹${contest.entryFee.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Slots Info - Wrap for small screens
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people, size: 20, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Slots: $slotsFilled/${contest.totalSlots}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.numbers, size: 20, color: Colors.purple),
                      const SizedBox(width: 8),
                      Text(
                        'Available: ${availableDigits.length}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Selected Digits Preview
              if (contest.selectedDigits.isNotEmpty) ...[
                const Text(
                  'Selected Digits:',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: contest.selectedDigits.map((digit) {
                    return Chip(
                      label: Text('$digit'),
                      backgroundColor: Colors.grey[300],
                      padding: EdgeInsets.zero,
                    );
                  }).toList(),
                ),
              ],

              // Join Button
              if (!isDisabled) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _contestController.selectContest(contest);
                      Get.to(() => DigitSelectionScreen(
                            contestId: contest.id,
                            matchId: contest.matchId,
                          ));
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Join Contest'),
                  ),
                ),
              ] else if (isStopTimePassed) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Times Up',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    });
  }
}

