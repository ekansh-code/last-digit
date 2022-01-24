import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum SnackBarMessageType { error, success, warning }

void DisplaySnackBar(SnackBarMessageType snackBarMessageType,
    {required String message,int? durationInMs}) {
 final String title = snackBarMessageType == SnackBarMessageType.success
      ? 'Success'
      : snackBarMessageType == SnackBarMessageType.warning
          ? 'Warning'
          : 'Error';
 final Icon icon = snackBarMessageType == SnackBarMessageType.success
      ? Icon(Icons.done_outline_sharp)
      : snackBarMessageType == SnackBarMessageType.warning
          ? Icon(Icons.warning_amber_sharp)
          : Icon(Icons.error_outline_sharp);

 final Color bgColor = snackBarMessageType == SnackBarMessageType.success
      ? Colors.greenAccent
      : snackBarMessageType == SnackBarMessageType.warning
          ? Colors.amber
          : Colors.redAccent;
  Get.snackbar(
    title,
    message,
    backgroundColor: bgColor,
    snackPosition: SnackPosition.BOTTOM,
    icon: icon,
    padding: const EdgeInsets.all(8.0),
    margin: const EdgeInsets.all(16.0),
    duration: Duration(milliseconds: durationInMs??2000),
  );
}
