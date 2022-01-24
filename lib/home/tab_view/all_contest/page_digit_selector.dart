import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_colors.dart';

class DigitSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: Get.width,
            height: Get.height * 0.5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    number('1'),
                    number('2'),
                    number('3'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    number('4'),
                    number('5'),
                    number('6'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    number('7'),
                    number('8'),
                    number('9'),
                  ],
                ),
                number('0'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () {
                                Get.back();
                              },
                              child: Text('Cancel',style: TextStyle(color: Colors.brown),))),
                      const SizedBox(width: 16),
                      Expanded(child: ElevatedButton(onPressed: () {}, child: Text('Done')))
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget number(String text) {
    return InkWell(
      child: Container(
          child: Center(
              child: Text(
            text,
            style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
          )),
          color: AppColors.appColor,
          height: 50,
          width: Get.width/4),
      onTap: () {},
    );
  }
}
