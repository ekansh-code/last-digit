import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';
import '../models/user_model.dart';
import '../utils/snackbar_helper.dart';

/// Authentication Controller
/// Manages authentication state and operations
class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final LocalStorageService _localStorageService = Get.find<LocalStorageService>();

  // Observable state
  Rx<User?> currentUser = Rx<User?>(null);
  Rx<UserModel?> currentUserModel = Rx<UserModel?>(null);
  Rx<bool> isLoading = false.obs;
  Rx<bool> isAdmin = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkAuthState();
    _checkPersistentLogin();
  }

  /// Check for persistent login on app startup
  Future<void> _checkPersistentLogin() async {
    try {
      if (_localStorageService.isLoggedIn && _authService.isLoggedIn) {
        // User has persistent login, restore session
        await refreshUserData();
        await checkAdminStatus();
      }
    } catch (e) {
      // If error, clear persistent login
      await _localStorageService.clearLoginSession();
    }
  }

  /// Save login session to local storage
  Future<void> _saveLoginSession(String userId, String email, String role) async {
    try {
      await _localStorageService.saveLoginSession(
        userId: userId,
        email: email,
        role: role,
      );
    } catch (e) {
      // Log error but don't block login
      print('Failed to save login session: $e');
    }
  }

  /// Check authentication state
  void _checkAuthState() {
    _authService.currentUserStream.listen((user) {
      currentUser.value = user;
      if (user != null) {
        _loadUserData();
        _checkAdminStatus();
      } else {
        currentUserModel.value = null;
        isAdmin.value = false;
      }
    });
  }

  /// Load current user data
  Future<void> _loadUserData() async {
    try {
      final userModel = await _authService.getCurrentUserModel();
      currentUserModel.value = userModel;
      
      // Update role in local storage if user is logged in
      if (userModel != null && currentUser.value != null) {
        final email = currentUser.value!.email ?? '';
        await _saveLoginSession(
          currentUser.value!.uid,
          email,
          userModel.role,
        );
      }
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load user data');
    }
  }

  /// Check if user is admin
  Future<void> _checkAdminStatus() async {
    try {
      final admin = await _authService.isAdmin();
      isAdmin.value = admin;
      
      // Update role in local storage if user is logged in
      if (currentUser.value != null && currentUserModel.value != null) {
        final email = currentUser.value!.email ?? '';
        final role = admin ? 'admin' : currentUserModel.value!.role;
        await _saveLoginSession(
          currentUser.value!.uid,
          email,
          role,
        );
      }
    } catch (e) {
      isAdmin.value = false;
    }
  }

  /// Public method to check admin status (for external use)
  Future<void> checkAdminStatus() async {
    await _checkAdminStatus();
  }

  /// Sign up with email and password
  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      isLoading.value = true;
      await _authService.signUpWithEmailPassword(
        email: email,
        password: password,
        name: name,
      );
      await _loadUserData();
      await _checkAdminStatus();
      
      // Save login session
      final user = currentUser.value;
      final userModel = currentUserModel.value;
      if (user != null) {
        final role = userModel?.role ?? (isAdmin.value ? 'admin' : 'user');
        await _saveLoginSession(user.uid, email, role);
      }
      
      // Navigate based on role
      if (isAdmin.value) {
        Get.offAllNamed('/admin-dashboard');
      } else {
        Get.offAllNamed('/home');
      }
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      SnackbarHelper.showError(message: errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign in with email and password
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      await _authService.signInWithEmailPassword(
        email: email,
        password: password,
      );
      await _loadUserData();
      await _checkAdminStatus();
      
      // Save login session
      final user = currentUser.value;
      final userModel = currentUserModel.value;
      if (user != null) {
        final role = userModel?.role ?? (isAdmin.value ? 'admin' : 'user');
        await _saveLoginSession(user.uid, email, role);
      }
      
      // Navigate based on role
      if (isAdmin.value) {
        Get.offAllNamed('/admin-dashboard');
      } else {
        Get.offAllNamed('/home');
      }
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      SnackbarHelper.showError(message: errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      await _authService.signInWithGoogle();
      await _loadUserData();
      await _checkAdminStatus();
      
      // Save login session
      final user = currentUser.value;
      final userModel = currentUserModel.value;
      if (user != null) {
        final email = user.email ?? '';
        final role = userModel?.role ?? (isAdmin.value ? 'admin' : 'user');
        await _saveLoginSession(user.uid, email, role);
      }
      
      // Navigate based on role
      if (isAdmin.value) {
        Get.offAllNamed('/admin-dashboard');
      } else {
        Get.offAllNamed('/home');
      }
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      SnackbarHelper.showError(message: errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      isLoading.value = true;
      
      // Clear persistent login
      await _localStorageService.clearLoginSession();
      
      // Sign out from Firebase
      await _authService.signOut();
      
      // Clear all controllers
      currentUserModel.value = null;
      currentUser.value = null;
      isAdmin.value = false;
      
      // Clear GetX controllers (optional, but good practice)
      // Get.delete<WalletController>();
      // Get.delete<MatchController>();
      // Get.delete<ContestController>();
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to sign out');
    } finally {
      isLoading.value = false;
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      isLoading.value = true;
      await _authService.resetPassword(email);
      SnackbarHelper.showSuccess(
        message: 'Password reset email sent. Please check your inbox.',
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      SnackbarHelper.showError(message: errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh user data
  Future<void> refreshUserData() async {
    await _loadUserData();
  }
}
