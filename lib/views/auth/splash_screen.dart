import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/controllers/auth_controller.dart';
import 'package:last_digit/services/auth_service.dart';
import 'package:last_digit/services/local_storage_service.dart';


class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    _checkPersistentLogin();

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
  /// Check for persistent login and restore session
  void _checkPersistentLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final localStorageService = Get.find<LocalStorageService>();
        final authService = Get.find<AuthService>();
        final authController = Get.find<AuthController>();

        // Check if user was logged in
        if (localStorageService.isLoggedIn) {
          // Check if Firebase Auth still has the user
          if (authService.isLoggedIn) {
            // User is still authenticated, restore session
            await authController.refreshUserData();
            await authController.checkAdminStatus();

            // Wait a bit for data to load
            await Future.delayed(const Duration(milliseconds: 500));

            // Navigate based on role
            final role = localStorageService.role ?? 'user';
            if (role == 'admin' || authController.isAdmin.value) {
              Get.offAllNamed('/admin-dashboard');
            } else {
              Get.offAllNamed('/home');
            }
          } else {
            // Firebase session expired, clear local storage
            await localStorageService.clearLoginSession();
          }
        }
      } catch (e) {
        // If any error occurs, clear storage and stay on login
        try {
          final localStorageService = Get.find<LocalStorageService>();
          await localStorageService.clearLoginSession();
        } catch (_) {
          // Ignore errors during cleanup
        }
      }
    });
  }
}
