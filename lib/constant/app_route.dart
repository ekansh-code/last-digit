

import 'package:get/get.dart';
import 'package:last_digit/home/homeScreen.dart';
import 'package:last_digit/home/tab_view/all_contest/page_all_contest.dart';
import 'package:last_digit/views/auth/otp_screen.dart';
import 'package:last_digit/views/auth/page_sign_in.dart';

class AppRoutes {
  // static const SPLASH = '/';
  static const signInScreen = '/signIn-Screen';
  static const otpScreen = '/otp-Screen';
  static const homeScreen = '/home-Screen';
  static const allContest = '/home-Screen';

  AppRoutes._();
  static final routes = [
    GetPage(name: signInScreen, page: () => SignInPage()),
    GetPage(name: otpScreen, page: () => OtpScreen()),
    GetPage(name: homeScreen, page: () => HomeScreen()),
    GetPage(name: allContest, page: () => AllContestScreen()),
  ];
}
