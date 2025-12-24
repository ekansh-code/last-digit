import 'package:get/get.dart';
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
  Rx<bool> isLoading = false.obs;

  /// Load contests for a match
  void loadContestsForMatch(String matchId) {
    try {
      _firestoreService.getContestsByMatchId(matchId).listen((contestsList) {
        contests.value = contestsList;
      });
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load contests');
    }
  }

  /// Load all contests (for admin dashboard)
  void loadAllContests() {
    try {
      _firestoreService.getAllContests().listen((contestsList) {
        allContests.value = contestsList;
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
    try {
      _firestoreService.getContestParticipants(contestId).listen((participantsList) {
        participants.value = participantsList;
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

      // Debit wallet
      await _walletController.debitAmount(
        contest.entryFee,
        'Contest entry fee - Contest: $contestId',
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

      // Update contest with selected digit
      await _firestoreService.addSelectedDigit(contestId, digit);

      // Update contest status if full
      if (contest.selectedDigits.length + 1 >= contest.totalSlots) {
        await _firestoreService.updateContest(
          contest.copyWith(status: 'full'),
        );
      }

      SnackbarHelper.showSuccess(message: 'Successfully joined the contest!');
      Get.back();
    } catch (e) {
      SnackbarHelper.showError(message: e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  /// Get user's contests
  Stream<List<ContestParticipantModel>> getUserContests() {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) {
      return Stream.value([]);
    }
    return _firestoreService.getUserContests(userId);
  }
}

