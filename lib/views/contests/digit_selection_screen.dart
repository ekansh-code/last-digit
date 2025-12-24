import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/contest_controller.dart';
import '../../controllers/match_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/contest_model.dart';
import '../../utils/snackbar_helper.dart';

/// Digit Selection Screen
/// Allows user to select a digit (0-9) for the contest
class DigitSelectionScreen extends StatefulWidget {
  final String contestId;
  final String matchId;

  const DigitSelectionScreen({
    super.key,
    required this.contestId,
    required this.matchId,
  });

  @override
  State<DigitSelectionScreen> createState() => _DigitSelectionScreenState();
}

class _DigitSelectionScreenState extends State<DigitSelectionScreen> {
  final ContestController _contestController = Get.find<ContestController>();
  final MatchController _matchController = Get.find<MatchController>();
  final AuthController _authController = Get.find<AuthController>();

  int? _selectedDigit;
  int _selectedInning = 1; // 1 or 2

  @override
  void initState() {
    super.initState();
    _loadContest();
  }

  void _loadContest() {
    _contestController.loadContestsForMatch(widget.matchId);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Select Digit'),
        ),
        resizeToAvoidBottomInset: true,
        body: Obx(() {
        final contest = _contestController.contests.firstWhereOrNull(
          (c) => c.id == widget.contestId,
        );

        if (contest == null) {
          return const Center(child: CircularProgressIndicator());
        }

        // Get match to check stopTime
        final match = _matchController.getMatchById(widget.matchId);
        final isStopTimePassed = match?.isStopTimePassed ?? false;
        
        // Get wallet balance
        final walletBalance = _authController.currentUserModel.value?.walletBalance ?? 0.0;
        final hasInsufficientBalance = walletBalance < contest.entryFee;
        
        final availableDigits = contest.availableDigits;
        final slotsRemaining = contest.totalSlots - contest.selectedDigits.length;
        final canJoin = !isStopTimePassed && !hasInsufficientBalance && !contest.isFull;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Contest Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Entry Fee: ₹${contest.entryFee.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // Wallet Balance
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue[200]!),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet,
                                  size: 16,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '₹${walletBalance.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Slots Remaining: $slotsRemaining/${contest.totalSlots}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Available Digits: ${availableDigits.length}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (isStopTimePassed) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time, color: Colors.red, size: 16),
                              const SizedBox(width: 8),
                              const Text(
                                'Times Up: Contest entry closed',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else if (hasInsufficientBalance) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning, color: Colors.orange, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'Insufficient balance. Need ₹${(contest.entryFee - walletBalance).toStringAsFixed(0)} more',
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Inning Selection
              const Text(
                'Select Inning:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('1st Inning'),
                      selected: _selectedInning == 1,
                      onSelected: (selected) {
                        setState(() {
                          _selectedInning = 1;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('2nd Inning'),
                      selected: _selectedInning == 2,
                      onSelected: (selected) {
                        setState(() {
                          _selectedInning = 2;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Digit Selection
              const Text(
                'Select Digit (0-9):',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Digit Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: 10,
                itemBuilder: (context, index) {
                  final digit = index;
                  final isAvailable = availableDigits.contains(digit);
                  final isSelected = _selectedDigit == digit;

                  return InkWell(
                    onTap: isAvailable
                        ? () {
                            setState(() {
                              _selectedDigit = digit;
                            });
                          }
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.green
                            : isAvailable
                                ? Colors.blue[100]
                                : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                            ? Border.all(color: Colors.green, width: 3)
                            : null,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$digit',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : isAvailable
                                        ? Colors.blue[900]
                                        : Colors.grey[600],
                              ),
                            ),
                            if (!isAvailable)
                              const Icon(
                                Icons.lock,
                                size: 16,
                                color: Colors.grey,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Join Button
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (canJoin &&
                              _selectedDigit != null &&
                              !_contestController.isLoading.value)
                          ? () => _joinContest(contest)
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: canJoin ? Colors.green : Colors.grey,
                      ),
                      child: _contestController.isLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isStopTimePassed
                                  ? 'Times Up'
                                  : hasInsufficientBalance
                                      ? 'Insufficient Balance'
                                      : 'Join Contest',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  )),
            ],
          ),
        );
      }),
      ),
    );
  }

  void _joinContest(ContestModel contest) {
    if (_selectedDigit == null) {
      SnackbarHelper.showError(message: 'Please select a digit');
      return;
    }

    _contestController.joinContest(
      contestId: widget.contestId,
      matchId: widget.matchId,
      digit: _selectedDigit!,
      inning: _selectedInning,
    );
  }
}

