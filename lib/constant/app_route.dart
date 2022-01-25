

import 'package:get/get.dart';
import 'package:last_digit/views/auth/otp_screen.dart';
import 'package:last_digit/views/auth/page_sign_in.dart';
import 'package:last_digit/views/home/homeScreen.dart';
import 'package:last_digit/views/home/tab_view/all_contest/page_digit_selector.dart';
import 'package:last_digit/views/user_details/page_user_details.dart';

class AppRoutes {
  // static const SPLASH = '/';
  static const signInScreen = '/signIn-Screen';
  static const otpScreen = '/otp-Screen';
  static const homeScreen = '/home-Screen';
  static const digitSelector = '/digit-Selector';
  static const userDetail = '/user-Detail';

  AppRoutes._();
  static final routes = [
    GetPage(name: signInScreen, page: () => SignInPage()),
    GetPage(name: otpScreen, page: () => OtpScreen()),
    GetPage(name: homeScreen, page: () => HomeScreen()),
    GetPage(name: digitSelector, page: () => DigitSelector()),
    GetPage(name: userDetail, page: () => UserDetailScreen()),
  ];
}
