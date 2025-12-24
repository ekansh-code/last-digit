import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/match_controller.dart';
import '../../utils/snackbar_helper.dart';

/// Create Contest Screen
/// Admin-only screen for creating contests under a match
class CreateContestScreen extends StatefulWidget {
  final String? matchId; // Optional: pre-select a match

  const CreateContestScreen({super.key, this.matchId});

  @override
  State<CreateContestScreen> createState() => _CreateContestScreenState();
}

class _CreateContestScreenState extends State<CreateContestScreen> {
  final AdminController _adminController = Get.find<AdminController>();
  final MatchController _matchController = Get.find<MatchController>();
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _entryFeeController = TextEditingController();
  String? _selectedMatchId;

  @override
  void initState() {
    super.initState();
    _selectedMatchId = widget.matchId;
    _matchController.loadMatches();
  }

  @override
  void dispose() {
    _entryFeeController.dispose();
    super.dispose();
  }

  void _createContest() {
    if (_formKey.currentState!.validate()) {
      if (_selectedMatchId == null) {
        SnackbarHelper.showError(message: 'Please select a match');
        return;
      }

      final entryFee = double.tryParse(_entryFeeController.text.trim());
      if (entryFee == null || entryFee <= 0) {
        SnackbarHelper.showError(message: 'Please enter a valid entry fee');
        return;
      }

      _adminController.createContest(
        matchId: _selectedMatchId!,
        entryFee: entryFee,
      ).then((_) async {
        // Success snackbar already shown in controller
        // Wait a bit for snackbar to appear, then navigate back
        // Tab navigation will happen automatically via AdminController
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          Get.back();
        }
      }).catchError((error) {
        // Error snackbar already shown in controller
        // Don't navigate back on error
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Contest'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Match Selection
              const Text(
                'Select Match',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                if (_matchController.matches.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text('No matches available. Create a match first.'),
                      ),
                    ),
                  );
                }

                return Card(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedMatchId,
                      isExpanded: true,
                      hint: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text('Select a match'),
                      ),
                      items: _matchController.matches.map((match) {
                        return DropdownMenuItem<String>(
                          value: match.id,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${match.team1} vs ${match.team2}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${match.status.toUpperCase()} • ID: ${match.id.substring(0, 8)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          _selectedMatchId = value;
                        });
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),

              // Entry Fee Input
              TextFormField(
                controller: _entryFeeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Entry Fee (₹)',
                  hintText: 'e.g., 100',
                  prefixIcon: const Icon(Icons.account_balance_wallet),
                  prefixText: '₹ ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter entry fee';
                  }
                  final fee = double.tryParse(value.trim());
                  if (fee == null || fee <= 0) {
                    return 'Entry fee must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Contest Info Card
              Card(
                color: Colors.purple[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Contest Details',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Icon(Icons.people, size: 16),
                          SizedBox(width: 8),
                          Text('Max Participants: 10 (Fixed)'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Row(
                        children: [
                          Icon(Icons.numbers, size: 16),
                          SizedBox(width: 8),
                          Text('Allowed Digits: 0-9'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.account_balance_wallet, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Entry Fee: ₹${_entryFeeController.text.isEmpty ? "0" : _entryFeeController.text}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Create Button
              Obx(() => ElevatedButton(
                    onPressed: _adminController.isLoading.value
                        ? null
                        : _createContest,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.purple,
                    ),
                    child: _adminController.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create Contest',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

