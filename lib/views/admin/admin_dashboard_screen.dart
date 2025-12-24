import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/contest_controller.dart';
import '../../controllers/match_controller.dart';
import '../../models/user_model.dart';
import '../../models/match_model.dart';
import '../../models/contest_model.dart';
import '../../utils/snackbar_helper.dart';
import '../../routes/app_routes.dart';
import 'create_match_screen.dart';
import 'create_contest_screen.dart';

/// Admin Dashboard Screen
/// Admin-only features with match and contest creation
class AdminDashboardScreen extends StatefulWidget {
  AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final AdminController _adminController = Get.find<AdminController>();
  final AuthController _authController = Get.find<AuthController>();
  final MatchController _matchController = Get.find<MatchController>();
  final ContestController _contestController = Get.find<ContestController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    
    // Load all contests for admin dashboard
    _contestController.loadAllContests();
    
    // Listen for tab navigation requests
    ever(_adminController.selectedTabIndex, (int index) {
      if (index >= 0 && index < _tabController.length && mounted) {
        _tabController.animateTo(index);
        // Reset the index after navigation
        Future.delayed(const Duration(milliseconds: 100), () {
          _adminController.selectedTabIndex.value = -1;
        });
      }
    });
    
    // Verify admin access on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _verifyAdminAccess();
    });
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
          title: const Text('Admin Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _authController.signOut(),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Users', icon: Icon(Icons.people)),
              Tab(text: 'Matches', icon: Icon(Icons.sports_cricket)),
              Tab(text: 'Completed Matches', icon: Icon(Icons.check_circle)),
              Tab(text: 'Contests', icon: Icon(Icons.emoji_events)),
              Tab(text: 'Completed Contests', icon: Icon(Icons.emoji_events)),
              Tab(text: 'Create', icon: Icon(Icons.add_circle)),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildUsersTab(),
            _buildMatchesTab(),
            _buildCompletedMatchesTab(),
            _buildContestsTab(),
            _buildCompletedContestsTab(),
            _buildCreateTab(),
          ],
        ),
      ),
    );
  }

  /// Verify admin access and redirect if not admin
  void _verifyAdminAccess() {
      _adminController.checkAdminAccess().then((isAdmin) {
      if (!isAdmin) {
        SnackbarHelper.showError(
          message: 'Admin access required',
          title: 'Access Denied',
        );
        Get.offAllNamed('/home');
      }
    });
  }

  Widget _buildUsersTab() {
    return Obx(() {
      final users = _adminController.users;
      if (users.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return _buildUserCard(user);
        },
      );
    });
  }

  Widget _buildUserCard(UserModel user) {
    // Get user email from Firebase Auth
    final userEmail = _authController.currentUser.value?.email ?? 'N/A';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          backgroundImage: user.profileImageUrl != null
              ? NetworkImage(user.profileImageUrl!)
              : null,
          child: user.profileImageUrl == null
              ? Text(
                  user.name.isNotEmpty
                      ? user.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(color: Colors.white),
                )
              : null,
        ),
        title: Text(user.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${user.id == _authController.currentUser.value?.uid ? userEmail : "N/A"}'),
            Text('Phone: ${user.phoneNumber ?? "Not set"}'),
          ],
        ),
        trailing: Text(
          '₹${user.walletBalance.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('User ID: ${user.id}'),
                const SizedBox(height: 8),
                Text('Role: ${user.role}'),
                const SizedBox(height: 8),
                Text('Created: ${DateFormat('MMM dd, yyyy').format(user.createdAt)}'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAddMoneyDialog(user),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Money'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          minimumSize: const Size(0, 44),
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddMoneyDialog(UserModel user) {
    final amountController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: Text('Add Money to ${user.name}'),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount (₹)',
            border: OutlineInputBorder(),
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              minimumSize: const Size(0, 44),
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                _adminController.addMoneyToWallet(user.id, amount);
                Get.back();
              } else {
                SnackbarHelper.showError(message: 'Please enter a valid amount');
              }
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchesTab() {
    return Obx(() {
      // Filter out completed matches
      final activeMatches = _matchController.matches
          .where((match) => match.status != 'completed')
          .toList();
      
      if (activeMatches.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sports_cricket, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('No active matches available'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Get.to(() => const CreateMatchScreen()),
                icon: const Icon(Icons.add),
                label: const Text('Create Match'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          // Create Match Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => Get.to(() => const CreateMatchScreen()),
              icon: const Icon(Icons.add),
              label: const Text('Create New Match'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                minimumSize: const Size(0, 44),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          // Matches List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: activeMatches.length,
              itemBuilder: (context, index) {
                final match = activeMatches[index];
                return _buildMatchCard(match, showCompleteAction: true);
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCompletedMatchesTab() {
    return Obx(() {
      // Filter only completed matches
      final completedMatches = _matchController.matches
          .where((match) => match.status == 'completed')
          .toList();
      
      if (completedMatches.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No completed matches yet'),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: completedMatches.length,
        itemBuilder: (context, index) {
          final match = completedMatches[index];
          return _buildMatchCard(match, showCompleteAction: false);
        },
      );
    });
  }

  Widget _buildMatchCard(MatchModel match, {bool showCompleteAction = false}) {
    // Status badge configuration
    Color statusColor;
    Color statusBgColor;
    IconData statusIcon;
    String statusText;
    
    switch (match.status.toLowerCase()) {
      case 'live':
        statusColor = Colors.green;
        statusBgColor = Colors.green.shade50;
        statusIcon = Icons.live_tv;
        statusText = 'LIVE';
        break;
      case 'completed':
        statusColor = Colors.grey;
        statusBgColor = Colors.grey.shade50;
        statusIcon = Icons.check_circle;
        statusText = 'COMPLETED';
        break;
      default: // upcoming
        statusColor = Colors.blue;
        statusBgColor = Colors.blue.shade50;
        statusIcon = Icons.schedule;
        statusText = 'UPCOMING';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to contest list for this match
          _matchController.selectMatch(match);
          Get.toNamed(AppRoutes.contestList, arguments: match.id);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Match Title and Status Badge
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Match Name/Title
                        Text(
                          match.matchName.isNotEmpty
                              ? match.matchName
                              : '${match.team1} vs ${match.team2}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Teams
                        Text(
                          '${match.team1} vs ${match.team2}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Status Badge (Tappable for Upcoming/Live toggle)
                  GestureDetector(
                    onTap: match.status != 'completed' && showCompleteAction
                        ? () => _adminController.toggleMatchStatus(match.id)
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 16, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                          if (match.status != 'completed' && showCompleteAction)
                            const SizedBox(width: 4),
                          if (match.status != 'completed' && showCompleteAction)
                            Icon(
                              Icons.swap_horiz,
                              size: 12,
                              color: statusColor,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Time Information
              Row(
                children: [
                  Expanded(
                    child: _buildTimeInfo(
                      icon: Icons.play_circle_outline,
                      label: 'Start',
                      time: match.matchDate,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTimeInfo(
                      icon: Icons.stop_circle_outlined,
                      label: 'Stop',
                      time: match.stopTime,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Action Buttons Row - Wrap for small screens
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _matchController.selectMatch(match);
                        Get.toNamed(AppRoutes.matchDetails, arguments: match.id);
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit Scores'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _matchController.selectMatch(match);
                        Get.toNamed(AppRoutes.contestList, arguments: match.id);
                      },
                      icon: const Icon(Icons.emoji_events, size: 18),
                      label: const Text('View Contests'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                  if (showCompleteAction && match.status != 'completed')
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showCompleteMatchDialog(match),
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text('Complete'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          minimumSize: const Size(0, 44),
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeInfo({
    required IconData icon,
    required String label,
    required DateTime time,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('dd MMM yyyy, HH:mm').format(time),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  void _showCompleteMatchDialog(MatchModel match) {
    Get.dialog(
      AlertDialog(
        title: const Text('Mark Match as Completed'),
        content: Text(
          'Are you sure you want to mark "${match.team1} vs ${match.team2}" as completed?\n\n'
          'This will also mark all contests under this match as completed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _adminController.completeMatch(match.id);
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mark as Completed'),
          ),
        ],
      ),
    );
  }

  Widget _buildContestsTab() {
    return Obx(() {
      // Filter out completed contests
      final activeContests = _contestController.allContests
          .where((contest) => contest.status != 'completed')
          .toList();
      
      if (activeContests.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('No active contests available'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Get.to(() => const CreateContestScreen()),
                icon: const Icon(Icons.add),
                label: const Text('Create Contest'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          // Create Contest Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => Get.to(() => const CreateContestScreen()),
              icon: const Icon(Icons.add),
              label: const Text('Create New Contest'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                minimumSize: const Size(0, 44),
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          // Contests List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: activeContests.length,
              itemBuilder: (context, index) {
                final contest = activeContests[index];
                return _buildContestCard(contest);
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCompletedContestsTab() {
    return Obx(() {
      // Filter only completed contests
      final completedContests = _contestController.allContests
          .where((contest) => contest.status == 'completed')
          .toList();
      
      if (completedContests.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No completed contests yet'),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: completedContests.length,
        itemBuilder: (context, index) {
          final contest = completedContests[index];
          return _buildContestCard(contest);
        },
      );
    });
  }

  Widget _buildContestCard(ContestModel contest) {
    // Get match details for display
    final match = _matchController.getMatchById(contest.matchId);
    final matchTitle = match != null
        ? (match.matchName.isNotEmpty
            ? match.matchName
            : '${match.team1} vs ${match.team2}')
        : 'Match ${contest.matchId.substring(0, 8)}';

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

    final availableDigits = contest.availableDigits.length;
    final participantsCount = contest.selectedDigits.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to contest details page
          _contestController.selectContest(contest);
          Get.toNamed(AppRoutes.contestDetails, arguments: contest.id);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Contest ID and Status
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.tag, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              'Contest ID',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.purple.shade200, width: 1),
                          ),
                          child: Text(
                            contest.id.toUpperCase(),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple[900],
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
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
              const SizedBox(height: 12),
              
              // Match ID
              Row(
                children: [
                  Icon(Icons.fingerprint, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Match ID:',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.grey.shade300, width: 1),
                      ),
                      child: Text(
                        contest.matchId.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                          letterSpacing: 0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Match Title with Teams and Navigation Button
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.blue.shade200, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Match Name (if available)
                    if (match != null && match.matchName.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(Icons.sports_cricket, size: 14, color: Colors.blue[700]),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              match.matchName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue[900],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Navigate to Match Button
                          InkWell(
                            onTap: () {
                              _matchController.selectMatch(match);
                              Get.toNamed(AppRoutes.matchDetails, arguments: match.id);
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade100,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.blue.shade300, width: 1),
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios,
                                size: 14,
                                color: Colors.blue[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    // Teams Display
                    if (match != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              match.team1,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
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
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (match.matchName.isEmpty) ...[
                            const SizedBox(width: 8),
                            // Navigate to Match Button (when no match name)
                            InkWell(
                              onTap: () {
                                _matchController.selectMatch(match);
                                Get.toNamed(AppRoutes.matchDetails, arguments: match.id);
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.blue.shade300, width: 1),
                                ),
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ] else ...[
                      // Fallback when match is null
                      Row(
                        children: [
                          Icon(Icons.sports_cricket, size: 14, color: Colors.blue[700]),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              matchTitle,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue[900],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              
              // Contest Details Grid
              Row(
                children: [
                  Expanded(
                    child: _buildContestInfoItem(
                      icon: Icons.account_balance_wallet,
                      label: 'Entry Fee',
                      value: '₹${contest.entryFee.toStringAsFixed(0)}',
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildContestInfoItem(
                      icon: Icons.people,
                      label: 'Participants',
                      value: '$participantsCount/${contest.totalSlots}',
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildContestInfoItem(
                      icon: Icons.numbers,
                      label: 'Digits Available',
                      value: '$availableDigits',
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildContestInfoItem(
                      icon: Icons.lock_outline,
                      label: 'Digits Taken',
                      value: '${contest.selectedDigits.length}',
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContestInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_circle_outline, size: 80, color: Colors.grey),
          const SizedBox(height: 24),
          const Text(
            'Quick Create',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create matches and contests for users',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Get.to(() => const CreateMatchScreen()),
              icon: const Icon(Icons.sports_cricket),
              label: const Text('Create Match'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                minimumSize: const Size(0, 48),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Get.to(() => const CreateContestScreen()),
              icon: const Icon(Icons.emoji_events),
              label: const Text('Create Contest'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                minimumSize: const Size(0, 48),
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
