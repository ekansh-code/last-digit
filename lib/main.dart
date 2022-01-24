import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/common/snack_bar.dart';
import 'package:last_digit/constant/app_route.dart';
import 'package:last_digit/home/homeScreen.dart';
import 'package:last_digit/theme_data.dart';
import 'package:last_digit/views/auth/otp_screen.dart';


void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
      GetMaterialApp(
        theme: myThemeData(),
        home: Home(),
        debugShowCheckedModeBanner: false,
        getPages: AppRoutes.routes,
      ),
    );
}

class Home extends StatelessWidget {
  const Home({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: OutlinedButton(
          child: Text('Start'),
          onPressed: () {
              // Get.toNamed(AppRoutes.signInScreen);
              Get.toNamed(AppRoutes.allContest);
          },
        ),
      ),
    );
  }
}
