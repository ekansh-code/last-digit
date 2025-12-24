import 'dart:async';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/contest_model.dart';
import '../models/contest_participant_model.dart';
import '../services/firestore_service.dart';
import '../controllers/wallet_controller.dart';
import '../controllers/auth_controller.dart';
import '../utils/snackbar_helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Contest Controller
/// Manages contest data and operations
class ContestController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final WalletController _walletController = Get.find<WalletController>();
  final AuthController _authController = Get.find<AuthController>();

  // Observable state
  RxList<ContestModel> contests = <ContestModel>[].obs;
  RxList<ContestModel> allContests = <ContestModel>[].obs; // All contests for admin
  Rx<ContestModel?> selectedContest = Rx<ContestModel?>(null);
  RxList<ContestParticipantModel> participants = <ContestParticipantModel>[].obs;
  RxList<ContestParticipantModel> userContests = <ContestParticipantModel>[].obs; // User's joined contests
  Rx<bool> isLoading = false.obs;
  
  // Stream subscriptions to manage
  StreamSubscription<List<ContestModel>>? _contestsSubscription;
  StreamSubscription<List<ContestModel>>? _allContestsSubscription;
  StreamSubscription<List<ContestParticipantModel>>? _participantsSubscription;
  StreamSubscription<List<ContestParticipantModel>>? _userContestsSubscription;

  @override
  void onInit() {
    super.onInit();
    // Listen to auth state changes to load/clear user contests
    ever(_authController.currentUser, (User? user) {
      if (user != null) {
        // User logged in, load their contests
        loadUserContests();
      } else {
        // User logged out, clear contests
        userContests.clear();
        _userContestsSubscription?.cancel();
      }
    });
  }

  @override
  void onClose() {
    _contestsSubscription?.cancel();
    _allContestsSubscription?.cancel();
    _participantsSubscription?.cancel();
    _userContestsSubscription?.cancel();
    super.onClose();
  }

  /// Load contests for a match
  void loadContestsForMatch(String matchId) {
    // Cancel existing subscription if any
    _contestsSubscription?.cancel();
    
    try {
      _contestsSubscription = _firestoreService
          .getContestsByMatchId(matchId)
          .listen((contestsList) {
        contests.value = contestsList;
      }, onError: (error) {
        SnackbarHelper.showError(
          message: 'Failed to load contests: ${error.toString()}',
        );
      });
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load contests');
    }
  }

  /// Load all contests (for admin dashboard)
  void loadAllContests() {
    // Cancel existing subscription if any
    _allContestsSubscription?.cancel();
    
    try {
      _allContestsSubscription = _firestoreService
          .getAllContests()
          .listen((contestsList) {
        allContests.value = contestsList;
      }, onError: (error) {
        SnackbarHelper.showError(
          message: 'Failed to load all contests: ${error.toString()}',
        );
      });
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load all contests');
    }
  }

  /// Get contests by status
  List<ContestModel> getContestsByStatus(String status) {
    return allContests.where((contest) => contest.status == status).toList();
  }

  /// Load participants for a contest
  void loadParticipantsForContest(String contestId) {
    // Cancel existing subscription if any
    _participantsSubscription?.cancel();
    
    try {
      _participantsSubscription = _firestoreService
          .getContestParticipants(contestId)
          .listen((participantsList) {
        participants.value = participantsList;
      }, onError: (error) {
        SnackbarHelper.showError(
          message: 'Failed to load participants: ${error.toString()}',
        );
      });
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load participants');
    }
  }

  /// Select a contest
  void selectContest(ContestModel contest) {
    selectedContest.value = contest;
    loadParticipantsForContest(contest.id);
  }

  /// Join contest with selected digit
  Future<void> joinContest({
    required String contestId,
    required String matchId,
    required int digit,
    required int inning,
  }) async {
    try {
      isLoading.value = true;

      final userId = _authController.currentUser.value?.uid;
      if (userId == null) {
        throw Exception('User not logged in');
      }

      // Check if user already joined
      final existingParticipant = await _firestoreService.getParticipant(
        contestId,
        userId,
      );
      if (existingParticipant != null) {
        throw Exception('You have already joined this contest');
      }

      // Get contest
      final contest = await _firestoreService.getContest(contestId);
      if (contest == null) {
        throw Exception('Contest not found');
      }

      // Get match to check stopTime
      final match = await _firestoreService.getMatch(matchId);
      if (match == null) {
        throw Exception('Match not found');
      }

      // Check if stopTime has passed
      if (match.isStopTimePassed) {
        throw Exception('Times Up: Contest entry closed. Stop time has passed.');
      }

      // Check if digit is available
      if (contest.selectedDigits.contains(digit)) {
        throw Exception('Digit already selected');
      }

      // Check if contest is full
      if (contest.isFull) {
        throw Exception('Contest is full');
      }

      // Check wallet balance
      final user = _authController.currentUserModel.value;
      if (user == null || user.walletBalance < contest.entryFee) {
        throw Exception('Insufficient wallet balance');
      }

      // Get match name for transaction description (match is guaranteed to be non-null here)
      final matchName = match.matchName.isNotEmpty
          ? match.matchName
          : '${match.team1} vs ${match.team2}';
      final transactionDescription = 'Contest Join - $matchName';

      // Debit wallet with proper description
      await _walletController.debitAmount(
        contest.entryFee,
        transactionDescription,
        contestId: contestId,
        matchId: matchId,
      );

      // Create participant
      final participantId = FirebaseFirestore.instance.collection('contest_participants').doc().id;
      final participant = ContestParticipantModel(
        id: participantId,
        contestId: contestId,
        matchId: matchId,
        userId: userId,
        selectedDigit: digit,
        selectedInning: inning,
        result: 'pending',
        joinedAt: DateTime.now(),
      );
      await _firestoreService.createContestParticipant(participant);
      print('✅ Created participant: $participantId for user: $userId, contest: $contestId');

      // Update contest with selected digit
      await _firestoreService.addSelectedDigit(contestId, digit);

      // Update contest status if full
      if (contest.selectedDigits.length + 1 >= contest.totalSlots) {
        await _firestoreService.updateContest(
          contest.copyWith(status: 'full'),
        );
      }

      // Reload user contests to show the newly joined contest
      loadUserContests();
      
      // Show success snackbar
      SnackbarHelper.showSuccess(message: 'Successfully joined the contest!');
      
      // Navigate back
      Get.back();
    } catch (e) {
      SnackbarHelper.showError(message: e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  /// Load user's contests (cached in controller)
  void loadUserContests() {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) {
      userContests.value = [];
      _userContestsSubscription?.cancel();
      return;
    }

    // Cancel existing subscription if any
    _userContestsSubscription?.cancel();

    try {
      _userContestsSubscription = _firestoreService
          .getUserContests(userId)
          .listen(
        (participantsList) {
          print('✅ Loaded ${participantsList.length} user contests');
          userContests.value = participantsList;
        },
        onError: (error) {
          print('❌ Error loading user contests: $error');
          // Handle errors gracefully
          final errorMessage = error.toString().replaceAll('Exception: ', '');
          if (!errorMessage.contains('index')) {
            // Only show snackbar for non-index errors (index errors are handled silently)
            SnackbarHelper.showError(
              message: 'Failed to load your contests: $errorMessage',
            );
          }
          userContests.value = [];
        },
        cancelOnError: false, // Keep listening even if there's an error
      );
    } catch (e) {
      print('❌ Exception in loadUserContests: $e');
      SnackbarHelper.showError(message: 'Failed to load your contests');
      userContests.value = [];
    }
  }

  /// Get user's contests (for backward compatibility - returns cached data)
  Stream<List<ContestParticipantModel>> getUserContests() {
    // Return a stream that emits the cached value
    return userContests.stream;
  }
}

