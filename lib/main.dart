import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'routes/app_routes.dart';
import 'utils/app_bindings.dart';
import 'services/local_storage_service.dart';
import 'services/auth_service.dart';
import 'controllers/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize bindings
  AppBindings().dependencies();
  
  // Initialize LocalStorageService
  final localStorageService = Get.find<LocalStorageService>();
  await localStorageService.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Check for persistent login
    _checkPersistentLogin();
    
    return GetMaterialApp(
      title: 'Last Digit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ),
      initialRoute: AppRoutes.login,
      getPages: AppRoutes.routes,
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
