import 'dart:async';
import 'package:get/get.dart';
import '../models/wallet_transaction_model.dart';
import '../services/firestore_service.dart';
import '../controllers/auth_controller.dart';
import '../utils/snackbar_helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Wallet Controller
/// Manages wallet operations
class WalletController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthController _authController = Get.find<AuthController>();

  // Observable state
  RxList<WalletTransactionModel> transactions = <WalletTransactionModel>[].obs;
  Rx<bool> isLoading = false.obs;
  
  // Stream subscription to manage
  StreamSubscription<List<WalletTransactionModel>>? _transactionsSubscription;

  @override
  void onInit() {
    super.onInit();
    // Listen to auth state changes to load/clear transactions
    // Use a small delay to ensure auth controller is fully initialized
    ever(_authController.currentUser, (user) {
      if (user != null) {
        // Small delay to ensure user data is loaded
        Future.delayed(const Duration(milliseconds: 100), () {
          loadTransactions();
        });
      } else {
        transactions.clear();
        _transactionsSubscription?.cancel();
      }
    });
    
    // Also check if user is already logged in after a short delay
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_authController.currentUser.value != null) {
        loadTransactions();
      }
    });
  }

  @override
  void onClose() {
    _transactionsSubscription?.cancel();
    super.onClose();
  }

  /// Get wallet balance
  double get walletBalance {
    return _authController.currentUserModel.value?.walletBalance ?? 0.0;
  }

  /// Load user transactions
  void loadTransactions() {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null || userId.isEmpty) {
      // Silently return if user is not logged in (don't log warning)
      transactions.value = [];
      return;
    }

    print('🔄 Loading transactions for user: $userId');

    // Cancel existing subscription if any
    _transactionsSubscription?.cancel();

    try {
      _transactionsSubscription = _firestoreService
          .getUserTransactions(userId)
          .listen(
        (transactionsList) {
          print('✅ Loaded ${transactionsList.length} transactions');
          transactions.value = transactionsList;
        },
        onError: (error) {
          print('❌ Error loading transactions: $error');
          // Handle Firestore index error
          if (error.toString().contains('index')) {
            SnackbarHelper.showError(
              message: 'Firestore index required. Please create the composite index for transactions collection.',
            );
          } else {
            SnackbarHelper.showError(
              message: 'Failed to load transactions: ${error.toString()}',
            );
          }
          transactions.value = [];
        },
        cancelOnError: false, // Keep listening even if there's an error
      );
    } catch (e) {
      print('❌ Exception in loadTransactions: $e');
      SnackbarHelper.showError(message: 'Failed to load transactions: ${e.toString()}');
      transactions.value = [];
    }
  }

  /// Debit amount from wallet
  Future<void> debitAmount(
    double amount,
    String description, {
    String? contestId,
    String? matchId,
  }) async {
    try {
      final userId = _authController.currentUser.value?.uid;
      if (userId == null) {
        throw Exception('User not logged in');
      }

      final user = _authController.currentUserModel.value;
      if (user == null) {
        throw Exception('User data not found');
      }

      if (user.walletBalance < amount) {
        throw Exception('Insufficient balance');
      }

      // Get match name if matchId is provided
      String? matchName;
      if (matchId != null) {
        try {
          final match = await _firestoreService.getMatch(matchId);
          if (match != null) {
            matchName = match.matchName.isNotEmpty
                ? match.matchName
                : '${match.team1} vs ${match.team2}';
          }
        } catch (e) {
          // If match fetch fails, continue without matchName
          print('Failed to fetch match for transaction: $e');
        }
      }

      // Capture opening balance before transaction
      final openingBalance = user.walletBalance;
      final closingBalance = openingBalance - amount;

      // Update wallet balance
      await _firestoreService.updateWalletBalance(userId, -amount);

      // Create transaction record with all required fields
      final transactionId = FirebaseFirestore.instance
          .collection('transactions')
          .doc()
          .id;
      final transaction = WalletTransactionModel(
        id: transactionId,
        userId: userId,
        type: 'DEBIT',
        amount: amount,
        description: description,
        contestId: contestId,
        matchId: matchId,
        matchName: matchName,
        openingBalance: openingBalance,
        closingBalance: closingBalance,
        reason: description, // Use description as reason
        createdAt: DateTime.now(),
      );
      
      print('💳 Creating DEBIT transaction:');
      print('   ID: $transactionId');
      print('   UserId: $userId');
      print('   Amount: $amount');
      print('   Opening Balance: $openingBalance');
      print('   Closing Balance: $closingBalance');
      print('   MatchId: $matchId');
      print('   ContestId: $contestId');
      
      try {
        await _firestoreService.createWalletTransaction(transaction);
        print('✅ Transaction created successfully');
      } catch (e) {
        print('❌ CRITICAL: Failed to create transaction: $e');
        // Don't throw here - wallet balance is already updated
        // But log the error for debugging
      }

      // Refresh user data to update wallet balance reactively
      await _authController.refreshUserData();
      
      // Small delay to ensure Firestore update is reflected
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      throw Exception('Failed to debit amount: ${e.toString()}');
    }
  }

  /// Credit amount to wallet (Admin only)
  Future<void> creditAmount(
    String userId,
    double amount,
    String description,
  ) async {
    try {
      // Get user to capture opening balance
      final user = await _firestoreService.getUser(userId);
      if (user == null) {
        throw Exception('User not found');
      }

      // Capture opening balance before transaction
      final openingBalance = user.walletBalance;
      final closingBalance = openingBalance + amount;

      // Update wallet balance
      await _firestoreService.updateWalletBalance(userId, amount);

      // Create transaction record with all required fields
      final transactionId = FirebaseFirestore.instance
          .collection('transactions')
          .doc()
          .id;
      final transaction = WalletTransactionModel(
        id: transactionId,
        userId: userId,
        type: 'CREDIT',
        amount: amount,
        description: description,
        openingBalance: openingBalance,
        closingBalance: closingBalance,
        reason: description, // Use description as reason
        createdAt: DateTime.now(),
      );
      
      print('💳 Creating CREDIT transaction:');
      print('   ID: $transactionId');
      print('   UserId: $userId');
      print('   Amount: $amount');
      print('   Opening Balance: $openingBalance');
      print('   Closing Balance: $closingBalance');
      
      try {
        await _firestoreService.createWalletTransaction(transaction);
        print('✅ Transaction created successfully');
      } catch (e) {
        print('❌ CRITICAL: Failed to create transaction: $e');
        // Don't throw here - wallet balance is already updated
        // But log the error for debugging
      }

      SnackbarHelper.showSuccess(message: 'Amount credited successfully');
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to credit amount');
    }
  }
}

