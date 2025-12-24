import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/match_controller.dart';
import '../../models/match_model.dart';

/// Match Details Screen (Admin)
/// Allows admin to enter match scores and manage match
class MatchDetailsScreen extends StatefulWidget {
  final String matchId;

  const MatchDetailsScreen({super.key, required this.matchId});

  @override
  State<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends State<MatchDetailsScreen> {
  final AdminController _adminController = Get.find<AdminController>();
  final MatchController _matchController = Get.find<MatchController>();
  
  final _formKey = GlobalKey<FormState>();
  final _inning1ScoreController = TextEditingController();
  final _inning2ScoreController = TextEditingController();
  
  MatchModel? _match;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMatch();
  }

  @override
  void dispose() {
    _inning1ScoreController.dispose();
    _inning2ScoreController.dispose();
    super.dispose();
  }

  void _loadMatch() {
    _match = _matchController.getMatchById(widget.matchId);
    if (_match != null) {
      _inning1ScoreController.text = _match!.inning1Score?.toString() ?? '';
      _inning2ScoreController.text = _match!.inning2Score?.toString() ?? '';
    }
    setState(() {});
  }

  Future<void> _saveScores() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final inning1Score = int.tryParse(_inning1ScoreController.text.trim());
    if (inning1Score == null || inning1Score < 0) {
      Get.snackbar('Error', 'Please enter a valid Inning 1 score');
      return;
    }

    final inning2Score = _inning2ScoreController.text.trim().isEmpty
        ? null
        : int.tryParse(_inning2ScoreController.text.trim());

    if (inning2Score != null && inning2Score < 0) {
      Get.snackbar('Error', 'Please enter a valid Inning 2 score');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _adminController.updateMatchScores(
        matchId: widget.matchId,
        inning1Score: inning1Score,
        inning2Score: inning2Score,
      );
      
      // Reload match data
      _matchController.loadMatches();
      _loadMatch();
      
      Get.snackbar(
        'Success',
        'Scores updated successfully. Results calculated for all participants.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Reload match if it changes
      final currentMatch = _matchController.getMatchById(widget.matchId);
      if (currentMatch != null && currentMatch.id != _match?.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadMatch();
        });
      }

      if (_match == null) {
        return SafeArea(
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Match Details'),
            ),
            body: const Center(child: CircularProgressIndicator()),
          ),
        );
      }

      // Allow score editing even for completed matches

      return SafeArea(
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              _match!.matchName.isNotEmpty
                  ? _match!.matchName
                  : '${_match!.team1} vs ${_match!.team2}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          resizeToAvoidBottomInset: true,
          body: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Match Info Card
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_match!.team1} vs ${_match!.team2}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Date: ${DateFormat('MMM dd, yyyy • hh:mm a').format(_match!.matchDate)}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Status: ${_match!.status.toUpperCase()}',
                          style: TextStyle(
                            color: _match!.status == 'live'
                                ? Colors.green
                                : _match!.status == 'completed'
                                    ? Colors.grey
                                    : Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Score Entry Section
                const Text(
                  'Enter Match Scores',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Inning 1 Score
                TextFormField(
                  controller: _inning1ScoreController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Inning 1 Score *',
                    hintText: 'Enter score (e.g., 187)',
                    prefixIcon: const Icon(Icons.numbers),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Inning 1 score is required';
                    }
                    final score = int.tryParse(value.trim());
                    if (score == null || score < 0) {
                      return 'Please enter a valid score';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Inning 2 Score
                TextFormField(
                  controller: _inning2ScoreController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Inning 2 Score (Optional)',
                    hintText: 'Enter score (e.g., 165)',
                    prefixIcon: const Icon(Icons.numbers),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      final score = int.tryParse(value.trim());
                      if (score == null || score < 0) {
                        return 'Please enter a valid score';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Current Scores Display
                if (_match!.inning1Score != null || _match!.inning2Score != null) ...[
                  const Text(
                    'Current Scores',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          if (_match!.inning1Score != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Inning 1:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${_match!.inning1Score} (Last digit: ${_match!.inning1Score! % 10})',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          if (_match!.inning1Score != null && _match!.inning2Score != null)
                            const Divider(),
                          if (_match!.inning2Score != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Inning 2:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${_match!.inning2Score} (Last digit: ${_match!.inning2Score! % 10})',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          if (_match!.scoreUpdatedAt != null) ...[
                            const Divider(),
                            Text(
                              'Updated: ${DateFormat('MMM dd, yyyy • hh:mm a').format(_match!.scoreUpdatedAt!)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveScores,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      minimumSize: const Size(0, 48),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Scores & Calculate Results',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      );
    });
  }
}

