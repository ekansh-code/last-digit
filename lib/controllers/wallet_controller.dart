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

  /// Get wallet balance
  double get walletBalance {
    return _authController.currentUserModel.value?.walletBalance ?? 0.0;
  }

  /// Load user transactions
  void loadTransactions() {
    final userId = _authController.currentUser.value?.uid;
    if (userId == null) return;

    try {
      _firestoreService.getUserTransactions(userId).listen((transactionsList) {
        transactions.value = transactionsList;
      });
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load transactions');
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

      // Update wallet balance
      await _firestoreService.updateWalletBalance(userId, -amount);

      // Create transaction record
      final transactionId = FirebaseFirestore.instance
          .collection('wallet_transactions')
          .doc()
          .id;
      final transaction = WalletTransactionModel(
        id: transactionId,
        userId: userId,
        type: 'debit',
        amount: amount,
        description: description,
        contestId: contestId,
        matchId: matchId,
        createdAt: DateTime.now(),
      );
      await _firestoreService.createWalletTransaction(transaction);

      // Refresh user data
      await _authController.refreshUserData();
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
      // Update wallet balance
      await _firestoreService.updateWalletBalance(userId, amount);

      // Create transaction record
      final transactionId = FirebaseFirestore.instance
          .collection('wallet_transactions')
          .doc()
          .id;
      final transaction = WalletTransactionModel(
        id: transactionId,
        userId: userId,
        type: 'credit',
        amount: amount,
        description: description,
        createdAt: DateTime.now(),
      );
      await _firestoreService.createWalletTransaction(transaction);

      SnackbarHelper.showSuccess(message: 'Amount credited successfully');
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to credit amount');
    }
  }
}

