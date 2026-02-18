import 'package:flutter/material.dart';
import 'package:last_digit/constant/app_colors.dart';

ThemeData myThemeData() {
  return ThemeData(
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.appColor,
      selectionHandleColor: AppColors.appColor,
    ),
    primaryColor: AppColors.appColor,
    progressIndicatorTheme: ProgressIndicatorThemeData(color: AppColors.progressIndicatorColor),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.appBarColor,
      elevation: 0,
      titleTextStyle: TextStyle(color: Colors.black, fontSize: 18.0, fontWeight: FontWeight.bold),
      iconTheme: IconThemeData(
        color: Colors.black,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, 40.0),
        side: BorderSide(width: 1.0, color: AppColors.appColor),
        textStyle: TextStyle(color: AppColors.btnTextColor, fontWeight: FontWeight.bold),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: AppColors.btnTextColor, minimumSize: Size(0, 40.0), backgroundColor: AppColors.appColor,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.btnTextColor,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      // default values for InputDecorator, TextField, and TextFormField
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.appColor),
      ),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.appColor),
      ),
      disabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: const Color(0xFF707070)),
      ),
      labelStyle: TextStyle(
        fontSize: 14,
        color: const Color(0xFF707070),
        height: 1.0,
      ),
      hintStyle: TextStyle(
        color: const Color(0xFF707070),
      ),
    ),
    iconTheme: IconThemeData(color: AppColors.iconColor),
  );
}
