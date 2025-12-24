import 'dart:async';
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
  /// Uses query without orderBy to avoid index requirement, sorts in memory
  Stream<List<ContestParticipantModel>> getUserContests(String userId) {
    print('🔍 Querying user contests for userId: $userId');
    return _firestore
        .collection('contest_participants')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      print('📊 Found ${snapshot.docs.length} documents for user: $userId');
      final participants = snapshot.docs
          .map((doc) {
            try {
              final data = doc.data();
              print('📄 Document ID: ${doc.id}, Data: $data');
              return ContestParticipantModel.fromMap(data);
            } catch (e) {
              print('❌ Error parsing document ${doc.id}: $e');
              rethrow;
            }
          })
          .toList();
      // Sort by joinedAt descending in memory (no index required)
      participants.sort((a, b) => b.joinedAt.compareTo(a.joinedAt));
      print('✅ Returning ${participants.length} sorted participants');
      return participants;
    });
  }

  /// Update participant result
  Future<void> updateParticipantResult(
    String participantId,
    String result, {
    int? inningScore,
    int? winningDigit,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'result': result,
      };
      if (inningScore != null) {
        updateData['inningScore'] = inningScore;
      }
      if (winningDigit != null) {
        updateData['winningDigit'] = winningDigit;
      }
      
      await _firestore
          .collection('contest_participants')
          .doc(participantId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update participant result: ${e.toString()}');
    }
  }

  /// Get all participants for a match
  Future<List<ContestParticipantModel>> getParticipantsByMatchId(String matchId) async {
    try {
      final query = await _firestore
          .collection('contest_participants')
          .where('matchId', isEqualTo: matchId)
          .get();
      
      return query.docs
          .map((doc) => ContestParticipantModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get participants: ${e.toString()}');
    }
  }

  /// Batch update participant results
  Future<void> batchUpdateParticipantResults(
    List<Map<String, dynamic>> updates,
  ) async {
    try {
      final batch = _firestore.batch();
      
      for (final update in updates) {
        final participantId = update['participantId'] as String;
        final updateData = <String, dynamic>{
          'result': update['result'],
        };
        if (update['inningScore'] != null) {
          updateData['inningScore'] = update['inningScore'];
        }
        if (update['winningDigit'] != null) {
          updateData['winningDigit'] = update['winningDigit'];
        }
        
        final participantRef = _firestore
            .collection('contest_participants')
            .doc(participantId);
        batch.update(participantRef, updateData);
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to batch update participant results: ${e.toString()}');
    }
  }

  // ==================== WALLET TRANSACTION OPERATIONS ====================

  /// Create wallet transaction
  Future<void> createWalletTransaction(
      WalletTransactionModel transaction) async {
    try {
      print('📝 Creating transaction: ${transaction.id} for user: ${transaction.userId}');
      print('📝 Transaction type: ${transaction.type}, amount: ${transaction.amount}');
      print('📝 Collection: transactions');
      
      final transactionMap = transaction.toMap();
      print('📝 Transaction map keys: ${transactionMap.keys.toList()}');
      
      await _firestore
          .collection('transactions')
          .doc(transaction.id)
          .set(transactionMap, SetOptions(merge: false));
      
      // Verify the transaction was created
      final doc = await _firestore
          .collection('transactions')
          .doc(transaction.id)
          .get();
      
      if (doc.exists) {
        print('✅ Transaction created and verified: ${transaction.id}');
        print('✅ Transaction userId in DB: ${doc.data()?['userId']}');
      } else {
        print('❌ Transaction document does not exist after creation!');
        throw Exception('Transaction document was not created');
      }
    } catch (e) {
      print('❌ CRITICAL ERROR - Failed to create transaction: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      throw Exception('Failed to create transaction: ${e.toString()}');
    }
  }

  /// Get user transactions
  /// Queries both 'transactions' and 'wallet_transactions' collections
  /// Uses query without orderBy to avoid index requirement, sorts in memory
  Stream<List<WalletTransactionModel>> getUserTransactions(String userId) {
    if (userId.isEmpty) {
      print('⚠️ getUserTransactions called with empty userId');
      return Stream.value(<WalletTransactionModel>[]);
    }
    
    print('🔍 Loading transactions for user: $userId');
    print('🔍 Querying both "transactions" and "wallet_transactions" collections');
    
    try {
      // Create streams for both collections
      final transactionsStream = _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .snapshots();
      
      final walletTransactionsStream = _firestore
          .collection('wallet_transactions')
          .where('userId', isEqualTo: userId)
          .snapshots();
      
      // Combine both streams using StreamController
      final controller = StreamController<List<WalletTransactionModel>>();
      QuerySnapshot? transactionsSnapshot;
      QuerySnapshot? walletTransactionsSnapshot;
      bool transactionsReceived = false;
      bool walletTransactionsReceived = false;
      
      StreamSubscription? transactionsSub;
      StreamSubscription? walletTransactionsSub;
      
      void processAndEmit() {
        // Only emit if both streams have received their initial data
        if (!transactionsReceived || !walletTransactionsReceived) {
          return;
        }
        
        final allTransactions = <WalletTransactionModel>[];
        
        // Process transactions from 'transactions' collection
        if (transactionsSnapshot != null) {
          for (final doc in transactionsSnapshot!.docs) {
            try {
              final data = doc.data() as Map<String, dynamic>;
              allTransactions.add(WalletTransactionModel.fromMap(data));
            } catch (e) {
              print('❌ Error parsing transaction doc ${doc.id}: $e');
            }
          }
        }
        
        // Process transactions from 'wallet_transactions' collection
        if (walletTransactionsSnapshot != null) {
          for (final doc in walletTransactionsSnapshot!.docs) {
            try {
              final data = doc.data() as Map<String, dynamic>;
              allTransactions.add(WalletTransactionModel.fromMap(data));
            } catch (e) {
              print('❌ Error parsing wallet_transaction doc ${doc.id}: $e');
            }
          }
        }
        
        // Remove duplicates based on transaction ID
        final uniqueTransactions = <String, WalletTransactionModel>{};
        for (final transaction in allTransactions) {
          if (!uniqueTransactions.containsKey(transaction.id)) {
            uniqueTransactions[transaction.id] = transaction;
          }
        }
        
        final finalTransactions = uniqueTransactions.values.toList();
        // Sort by createdAt descending
        finalTransactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        
        print('✅ Combined ${finalTransactions.length} unique transactions');
        controller.add(finalTransactions);
      }
      
      transactionsSub = transactionsStream.listen(
        (snapshot) {
          transactionsSnapshot = snapshot;
          transactionsReceived = true;
          print('📊 Received ${snapshot.docs.length} documents from "transactions" collection');
          if (snapshot.docs.isNotEmpty && snapshot.docs.length <= 3) {
            for (final doc in snapshot.docs) {
              final data = doc.data();
              print('📄 Transaction doc: ${doc.id}, type: ${data['type']}, amount: ${data['amount']}');
            }
          }
          processAndEmit();
        },
        onError: (error) {
          print('❌ Error in transactions stream: $error');
          transactionsSnapshot = null;
          transactionsReceived = true; // Mark as received even on error
          processAndEmit();
        },
      );
      
      walletTransactionsSub = walletTransactionsStream.listen(
        (snapshot) {
          walletTransactionsSnapshot = snapshot;
          walletTransactionsReceived = true;
          print('📊 Received ${snapshot.docs.length} documents from "wallet_transactions" collection');
          if (snapshot.docs.isNotEmpty && snapshot.docs.length <= 3) {
            for (final doc in snapshot.docs) {
              final data = doc.data();
              print('📄 Wallet Transaction doc: ${doc.id}, type: ${data['type']}, amount: ${data['amount']}');
            }
          }
          processAndEmit();
        },
        onError: (error) {
          print('❌ Error in wallet_transactions stream: $error');
          walletTransactionsSnapshot = null;
          walletTransactionsReceived = true; // Mark as received even on error
          processAndEmit();
        },
      );
      
      controller.onCancel = () {
        transactionsSub?.cancel();
        walletTransactionsSub?.cancel();
      };
      
      return controller.stream;
    } catch (e) {
      print('❌ Exception creating getUserTransactions stream: $e');
      return Stream.value(<WalletTransactionModel>[]);
    }
  }
}

