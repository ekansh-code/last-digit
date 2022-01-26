

import 'package:get/get.dart';
import 'package:last_digit/views/auth/otp_screen.dart';
import 'package:last_digit/views/auth/page_sign_in.dart';
import 'package:last_digit/views/home/homeScreen.dart';
import 'package:last_digit/views/home/tab_view/all_contest/page_digit_selector.dart';
import 'package:last_digit/views/user_details/edit_profile/page_edit_profile.dart';
import 'package:last_digit/views/user_details/page_user_details.dart';
import 'package:last_digit/views/user_details/wallet_history/page_wallet_history.dart';

class AppRoutes {
  // static const SPLASH = '/';
  static const signInScreen = '/signIn-Screen';
  static const otpScreen = '/otp-Screen';
  static const homeScreen = '/home-Screen';
  static const digitSelector = '/digit-Selector';
  static const userDetail = '/user-Detail';
  static const editProfile = '/edit-Profile';
  static const walletHistory = '/wallet-History';

  AppRoutes._();
  static final routes = [
    GetPage(name: signInScreen, page: () => SignInPage()),
    GetPage(name: otpScreen, page: () => OtpScreen()),
    GetPage(name: homeScreen, page: () => HomeScreen()),
    GetPage(name: digitSelector, page: () => DigitSelector()),
    GetPage(name: userDetail, page: () => UserDetailScreen()),
    GetPage(name: editProfile, page: () => EditProfileScreen()),
    GetPage(name: walletHistory, page: () => WalletHistoryScreen()),
  ];
}
