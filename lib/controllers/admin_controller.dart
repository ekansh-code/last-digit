import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/match_model.dart';
import '../models/contest_model.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../controllers/wallet_controller.dart';
import '../controllers/match_controller.dart';
import '../controllers/contest_controller.dart';
import '../utils/snackbar_helper.dart';

/// Admin Controller
/// Manages admin operations including match and contest creation
class AdminController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final WalletController _walletController = Get.find<WalletController>();
  final AuthService _authService = Get.find<AuthService>();
  final MatchController _matchController = Get.find<MatchController>();
  final ContestController _contestController = Get.find<ContestController>();

  // Observable state
  RxList<UserModel> users = <UserModel>[].obs;
  Rx<UserModel?> selectedUser = Rx<UserModel?>(null);
  Rx<bool> isLoading = false.obs;
  Rx<int> selectedTabIndex = (-1).obs; // -1 means no tab change, 0=Users, 1=Matches, 2=Contests, 3=Create

  @override
  void onInit() {
    super.onInit();
    loadAllUsers();
  }

  /// Check if current user is admin
  Future<bool> checkAdminAccess() async {
    return await _authService.isAdmin();
  }

  /// Load all users
  void loadAllUsers() {
    try {
      _firestoreService.getAllUsers().listen((usersList) {
        users.value = usersList;
      });
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load users');
    }
  }

  /// Select a user
  void selectUser(UserModel user) {
    selectedUser.value = user;
  }

  /// Add money to user wallet
  Future<void> addMoneyToWallet(String userId, double amount) async {
    try {
      isLoading.value = true;

      // Verify admin access
      final isAdmin = await checkAdminAccess();
      if (!isAdmin) {
        throw Exception('Unauthorized: Admin access required');
      }

      if (amount <= 0) {
        throw Exception('Amount must be greater than 0');
      }

      await _walletController.creditAmount(
        userId,
        amount,
        'Admin credit',
      );

      SnackbarHelper.showSuccess(message: 'Money added successfully');
    } catch (e) {
      SnackbarHelper.showError(message: e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  /// Create a new match
  Future<void> createMatch({
    required String matchName,
    required String team1,
    required String team2,
    required DateTime matchDate,
    required DateTime stopTime,
    String status = 'upcoming',
  }) async {
    try {
      isLoading.value = true;

      // Verify admin access
      final isAdmin = await checkAdminAccess();
      if (!isAdmin) {
        throw Exception('Unauthorized: Admin access required');
      }

      // Validate inputs
      if (matchName.trim().isEmpty) {
        throw Exception('Match name cannot be empty');
      }
      if (team1.trim().isEmpty || team2.trim().isEmpty) {
        throw Exception('Team names cannot be empty');
      }
      if (stopTime.isBefore(matchDate)) {
        throw Exception('Stop time must be after match date');
      }

      // Generate match ID
      final matchId = FirebaseFirestore.instance.collection('matches').doc().id;

      // Create match model
      final match = MatchModel(
        id: matchId,
        matchName: matchName.trim(),
        team1: team1.trim(),
        team2: team2.trim(),
        matchDate: matchDate,
        stopTime: stopTime,
        status: status,
        createdAt: DateTime.now(),
      );

      // Save to Firestore
      await _firestoreService.createMatch(match);

      // Refresh matches list
      _matchController.loadMatches();
      
      // Set tab index to Matches tab (index 1)
      selectedTabIndex.value = 1;
      
      SnackbarHelper.showSuccess(message: 'Match created successfully!');
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      // Show error snackbar and re-throw
      SnackbarHelper.showError(
        message: e.toString().replaceAll('Exception: ', ''),
      );
      rethrow;
    }
  }

  /// Create a new contest for a match
  Future<void> createContest({
    required String matchId,
    required double entryFee,
  }) async {
    try {
      isLoading.value = true;

      // Verify admin access
      final isAdmin = await checkAdminAccess();
      if (!isAdmin) {
        throw Exception('Unauthorized: Admin access required');
      }

      // Validate inputs
      if (matchId.trim().isEmpty) {
        throw Exception('Match ID cannot be empty');
      }

      if (entryFee <= 0) {
        throw Exception('Entry fee must be greater than 0');
      }

      // Verify match exists
      final match = await _firestoreService.getMatch(matchId);
      if (match == null) {
        throw Exception('Match not found');
      }

      // Check if stopTime has passed
      if (match.isStopTimePassed) {
        throw Exception('Cannot create contest: Match stop time has passed');
      }

      // Generate contest ID
      final contestId = FirebaseFirestore.instance.collection('contests').doc().id;

      // Create contest model
      final contest = ContestModel(
        id: contestId,
        matchId: matchId,
        entryFee: entryFee,
        totalSlots: 10, // Fixed
        selectedDigits: [], // Empty initially
        status: 'open', // Open by default
        createdAt: DateTime.now(),
      );

      // Save to Firestore
      await _firestoreService.createContest(contest);
      
      // Refresh contests list for the match
      _contestController.loadContestsForMatch(matchId);
      // Also refresh all contests list
      _contestController.loadAllContests();
      
      // Set tab index to Contests tab (index 3)
      selectedTabIndex.value = 3;
      
      SnackbarHelper.showSuccess(message: 'Contest created successfully!');
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      // Show error snackbar and re-throw
      SnackbarHelper.showError(
        message: e.toString().replaceAll('Exception: ', ''),
      );
      rethrow;
    }
  }

  /// Update match status
  Future<void> updateMatchStatus(String matchId, String status) async {
    try {
      isLoading.value = true;

      // Verify admin access
      final isAdmin = await checkAdminAccess();
      if (!isAdmin) {
        throw Exception('Unauthorized: Admin access required');
      }

      final match = await _firestoreService.getMatch(matchId);
      if (match == null) {
        throw Exception('Match not found');
      }

      final updatedMatch = match.copyWith(status: status);
      await _firestoreService.updateMatch(updatedMatch);

      SnackbarHelper.showSuccess(message: 'Match status updated');
    } catch (e) {
      SnackbarHelper.showError(message: e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  /// Mark match and all related contests as completed
  Future<void> completeMatch(String matchId) async {
    try {
      isLoading.value = true;

      // Verify admin access
      final isAdmin = await checkAdminAccess();
      if (!isAdmin) {
        throw Exception('Unauthorized: Admin access required');
      }

      // Get match
      final match = await _firestoreService.getMatch(matchId);
      if (match == null) {
        throw Exception('Match not found');
      }

      // Mark match as completed
      final updatedMatch = match.copyWith(status: 'completed');
      await _firestoreService.updateMatch(updatedMatch);

      // Mark all contests under this match as completed
      await _firestoreService.markContestsCompletedByMatch(matchId);

      // Refresh matches and contests lists
      _matchController.loadMatches();
      _contestController.loadAllContests();

      SnackbarHelper.showSuccess(
        message: 'Match and all related contests marked as completed',
      );
    } catch (e) {
      SnackbarHelper.showError(
        message: e.toString().replaceAll('Exception: ', ''),
      );
    } finally {
      isLoading.value = false;
    }
  }
}
