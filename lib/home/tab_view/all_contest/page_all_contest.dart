import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_colors.dart';
import 'package:last_digit/home/tab_view/all_contest/controller_all_contest.dart';
import 'package:last_digit/home/tab_view/all_contest/page_digit_selector.dart';

class AllContestScreen extends StatelessWidget {
  final AllContestController allContestController = Get.put(AllContestController());
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(
            onPressed: () {},
            child: Text(
              'Live Score',
              style: TextStyle(color: Colors.blue[900], fontWeight: FontWeight.bold),
            )),
        Expanded(
          child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                 Get.to(DigitSelector());
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Card(
                    elevation: 2,
                    color: Colors.grey[100],
                    child: Row(
                      children: [
                        Container(
                          height: 80,
                          width: 80,
                          color: AppColors.appColorPink,
                          child: Text('Ind\nvs\nAus',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          children: [
                            Icon(Icons.person, size: 50),
                            Text(
                              '120',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                            )
                          ],
                        ),
                        Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Entry fees 50',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              'Winning Price 400',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            )
                          ],
                        ),
                        Image.asset('assets/images/money.jpg', width: 50, height: 80),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
