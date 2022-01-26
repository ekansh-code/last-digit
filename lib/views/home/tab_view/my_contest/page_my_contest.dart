import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_colors.dart';

class MyContestScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10,
      itemBuilder: (context, index) {
        return Container(
          width: Get.width,
          height: Get.height * 0.25,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [AppColors.appColor, AppColors.appColorPink, AppColors.appBarColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey, width: 2.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey,
                blurRadius: 8.0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    'IND vs BAN',
                    style:
                        TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Text(
                    '05-05-2022',
                    style:
                        TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ],
              ),
              Text(
                'League Id : 554512',
                style: TextStyle(
                    color: Colors.yellowAccent, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Text(
                'Your Number was { 5 }',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
              ),
              Text(
                'Entry Fees = 40',
                style:
                    TextStyle(color: Colors.blue[700], fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'Winning amount = 500',
                style:
                    TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 20),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  alignment: Alignment.center,
                  color: Colors.redAccent,
                  width: 50,
                  child: Text(
                    'LIVE',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
