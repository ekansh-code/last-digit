import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:last_digit/constant/app_route.dart';
import 'package:last_digit/constant/globel.dart';
import 'package:last_digit/theme_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await GetStorage.init();
  runApp(GetMaterialApp(
    theme: myThemeData(),
    home: Home(),
    debugShowCheckedModeBanner: false,
    getPages: AppRoutes.routes,
  ));
}

class Home extends StatelessWidget {
  final userData = GetStorage();
  @override
  Widget build(BuildContext context) {
    GlobalConstant.isUserLoggedIn = userData.read('isUserLoggedIn');
    return Scaffold(
      body: Center(
        child: OutlinedButton(
          child: Text('Start'),
          onPressed: () {
            Get.toNamed(AppRoutes.homeScreen);
            // if (GlobalConstant.isUserLoggedIn != null && GlobalConstant.isUserLoggedIn == true) {
            //   Get.toNamed(AppRoutes.homeScreen);
            // } else {
            //   Get.toNamed(AppRoutes.signInScreen);
            // }
          },
        ),
      ),
    );
  }
}
