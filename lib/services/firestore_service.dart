import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../models/match_model.dart';
import '../models/contest_model.dart';
import '../models/contest_participant_model.dart';
import '../models/wallet_transaction_model.dart';

/// Firestore Service
/// Handles all Firestore database operations
class FirestoreService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== USER OPERATIONS ====================

  /// Create user document
  Future<void> createUser(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.id).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to create user: ${e.toString()}');
    }
  }

  /// Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: ${e.toString()}');
    }
  }

  /// Update user
  Future<void> updateUser(UserModel user) async {
    try {
      final updatedUser = user.copyWith(updatedAt: DateTime.now());
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(updatedUser.toMap());
    } catch (e) {
      throw Exception('Failed to update user: ${e.toString()}');
    }
  }

  /// Get all users (Admin only)
  Stream<List<UserModel>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    });
  }

  /// Update wallet balance
  Future<void> updateWalletBalance(String userId, double amount) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'walletBalance': FieldValue.increment(amount),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update wallet: ${e.toString()}');
    }
  }

  // ==================== MATCH OPERATIONS ====================

  /// Create match
  Future<void> createMatch(MatchModel match) async {
    try {
      await _firestore.collection('matches').doc(match.id).set(match.toMap());
    } catch (e) {
      throw Exception('Failed to create match: ${e.toString()}');
    }
  }

  /// Get match by ID
  Future<MatchModel?> getMatch(String matchId) async {
    try {
      final doc = await _firestore.collection('matches').doc(matchId).get();
      if (doc.exists) {
        return MatchModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get match: ${e.toString()}');
    }
  }

  /// Get all matches
  Stream<List<MatchModel>> getAllMatches() {
    return _firestore
        .collection('matches')
        .orderBy('matchDate', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MatchModel.fromMap(doc.data()))
          .toList();
    });
  }

  /// Update match
  Future<void> updateMatch(MatchModel match) async {
    try {
      await _firestore.collection('matches').doc(match.id).update(match.toMap());
    } catch (e) {
      throw Exception('Failed to update match: ${e.toString()}');
    }
  }

  // ==================== CONTEST OPERATIONS ====================

  /// Create contest
  Future<void> createContest(ContestModel contest) async {
    try {
      await _firestore
          .collection('contests')
          .doc(contest.id)
          .set(contest.toMap());
    } catch (e) {
      throw Exception('Failed to create contest: ${e.toString()}');
    }
  }

  /// Get contest by ID
  Future<ContestModel?> getContest(String contestId) async {
    try {
      final doc = await _firestore.collection('contests').doc(contestId).get();
      if (doc.exists) {
        return ContestModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get contest: ${e.toString()}');
    }
  }

  /// Get contests by match ID (Stream)
  Stream<List<ContestModel>> getContestsByMatchId(String matchId) {
    return _firestore
        .collection('contests')
        .where('matchId', isEqualTo: matchId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ContestModel.fromMap(doc.data()))
          .toList();
    });
  }

  /// Get all contests by match ID (Future - for batch operations)
  Future<List<ContestModel>> getAllContestsByMatchId(String matchId) async {
    try {
      final query = await _firestore
          .collection('contests')
          .where('matchId', isEqualTo: matchId)
          .get();
      
      return query.docs
          .map((doc) => ContestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get contests: ${e.toString()}');
    }
  }

  /// Get all contests (Stream - for admin dashboard)
  Stream<List<ContestModel>> getAllContests() {
    return _firestore
        .collection('contests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ContestModel.fromMap(doc.data()))
          .toList();
    });
  }

  /// Update contest
  Future<void> updateContest(ContestModel contest) async {
    try {
      await _firestore
          .collection('contests')
          .doc(contest.id)
          .update(contest.toMap());
    } catch (e) {
      throw Exception('Failed to update contest: ${e.toString()}');
    }
  }

  /// Mark all contests for a match as completed
  Future<void> markContestsCompletedByMatch(String matchId) async {
    try {
      // Get all contests for this match
      final contests = await getAllContestsByMatchId(matchId);
      
      // Update each contest to completed status
      final batch = _firestore.batch();
      for (final contest in contests) {
        if (contest.status != 'completed') {
          final updatedContest = contest.copyWith(status: 'completed');
          final contestRef = _firestore.collection('contests').doc(contest.id);
          batch.update(contestRef, updatedContest.toMap());
        }
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark contests as completed: ${e.toString()}');
    }
  }

  /// Add selected digit to contest
  Future<void> addSelectedDigit(String contestId, int digit) async {
    try {
      await _firestore.collection('contests').doc(contestId).update({
        'selectedDigits': FieldValue.arrayUnion([digit]),
      });
    } catch (e) {
      throw Exception('Failed to add selected digit: ${e.toString()}');
    }
  }

  // ==================== CONTEST PARTICIPANT OPERATIONS ====================

  /// Create contest participant
  Future<void> createContestParticipant(
      ContestParticipantModel participant) async {
    try {
      await _firestore
          .collection('contest_participants')
          .doc(participant.id)
          .set(participant.toMap());
    } catch (e) {
      throw Exception('Failed to create participant: ${e.toString()}');
    }
  }

  /// Get participant by contest and user ID
  Future<ContestParticipantModel?> getParticipant(
    String contestId,
    String userId,
  ) async {
    try {
      final query = await _firestore
          .collection('contest_participants')
          .where('contestId', isEqualTo: contestId)
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return ContestParticipantModel.fromMap(query.docs.first.data());
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get participant: ${e.toString()}');
    }
  }

  /// Get all participants for a contest
  Stream<List<ContestParticipantModel>> getContestParticipants(
      String contestId) {
    return _firestore
        .collection('contest_participants')
        .where('contestId', isEqualTo: contestId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ContestParticipantModel.fromMap(doc.data()))
          .toList();
    });
  }

  /// Get all contests joined by user
  Stream<List<ContestParticipantModel>> getUserContests(String userId) {
    return _firestore
        .collection('contest_participants')
        .where('userId', isEqualTo: userId)
        .orderBy('joinedAt', descending: true)
        .snapshots()
        .handleError((error) {
      // Handle missing index error
      if (error.toString().contains('index')) {
        throw Exception(
          'Firestore index required. Please create the composite index for contest_participants collection. '
          'Check the console for the index creation link.',
        );
      }
      throw error;
    }).map((snapshot) {
      return snapshot.docs
          .map((doc) => ContestParticipantModel.fromMap(doc.data()))
          .toList();
    });
  }

  /// Update participant result
  Future<void> updateParticipantResult(
    String participantId,
    String result,
  ) async {
    try {
      await _firestore
          .collection('contest_participants')
          .doc(participantId)
          .update({'result': result});
    } catch (e) {
      throw Exception('Failed to update participant result: ${e.toString()}');
    }
  }

  // ==================== WALLET TRANSACTION OPERATIONS ====================

  /// Create wallet transaction
  Future<void> createWalletTransaction(
      WalletTransactionModel transaction) async {
    try {
      await _firestore
          .collection('wallet_transactions')
          .doc(transaction.id)
          .set(transaction.toMap());
    } catch (e) {
      throw Exception('Failed to create transaction: ${e.toString()}');
    }
  }

  /// Get user transactions
  Stream<List<WalletTransactionModel>> getUserTransactions(String userId) {
    return _firestore
        .collection('wallet_transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => WalletTransactionModel.fromMap(doc.data()))
          .toList();
    });
  }
}

