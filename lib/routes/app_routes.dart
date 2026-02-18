import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../views/auth/login_screen.dart';
import '../views/home/home_screen.dart';
import '../views/contests/contest_list_screen.dart';
import '../views/contests/digit_selection_screen.dart';
import '../views/contests/my_contests_screen.dart';
import '../views/profile/profile_screen.dart';
import '../views/admin/admin_dashboard_screen.dart';
import '../views/admin/create_match_screen.dart';
import '../views/admin/create_contest_screen.dart';
import '../views/admin/contest_details_screen.dart';
import '../views/admin/match_details_screen.dart';
import '../views/transactions/transactions_screen.dart';
import '../views/transactions/transaction_details_screen.dart';
import '../services/auth_service.dart';
import '../views/auth/splash_screen.dart';

/// App Routes
/// Defines all routes in the application
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String contestList = '/contest-list';
  static const String digitSelection = '/digit-selection';
  static const String myContests = '/my-contests';
  static const String profile = '/profile';
  static const String adminDashboard = '/admin-dashboard';
  static const String createMatch = '/admin/create-match';
  static const String createContest = '/admin/create-contest';
  static const String contestDetails = '/admin/contest-details';
  static const String matchDetails = '/admin/match-details';
  static const String transactions = '/transactions';
  static const String transactionDetails = '/transaction-details';

  static List<GetPage> routes = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: home,
      page: () => HomeScreen(),
    ),
    GetPage(
      name: contestList,
      page: () {
        final args = Get.arguments;
        return ContestListScreen(
          matchId: args is String ? args : (args?['matchId'] ?? ''),
        );
      },
    ),
    GetPage(
      name: digitSelection,
      page: () => DigitSelectionScreen(
        contestId: Get.arguments['contestId'] ?? '',
        matchId: Get.arguments['matchId'] ?? '',
      ),
    ),
    GetPage(
      name: myContests,
      page: () => MyContestsScreen(),
    ),
    GetPage(
      name: profile,
      page: () => ProfileScreen(),
    ),
    GetPage(
      name: adminDashboard,
      page: () => AdminDashboardScreen(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: createMatch,
      page: () => const CreateMatchScreen(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: createContest,
      page: () {
        final args = Get.arguments;
        return CreateContestScreen(
          matchId: args is String ? args : (args?['matchId']),
        );
      },
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: contestDetails,
      page: () {
        final args = Get.arguments;
        return ContestDetailsScreen(
          contestId: args is String ? args : (args?['contestId'] ?? ''),
        );
      },
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: matchDetails,
      page: () {
        final args = Get.arguments;
        return MatchDetailsScreen(
          matchId: args is String ? args : (args?['matchId'] ?? ''),
        );
      },
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: transactions,
      page: () => TransactionsScreen(),
    ),
    GetPage(
      name: transactionDetails,
      page: () {
        final args = Get.arguments;
        return TransactionDetailsScreen(
          transactionId: args is String ? args : (args?['transactionId'] ?? ''),
        );
      },
    ),
  ];
}

/// Admin Middleware
/// Protects admin routes from non-admin users
class AdminMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<AuthService>();
    
    // Check if user is logged in
    if (!authService.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }

    // Note: Full admin check happens in the screen/controller
    // This middleware only checks authentication
    // Admin screens will verify admin access themselves
    return null; // Allow access - admin verification in screens
  }
}

