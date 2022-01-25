import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_colors.dart';

class DigitSelector extends StatelessWidget {
 final TextEditingController textEditingController=TextEditingController();
  @override
  Widget build(BuildContext context) {
    textEditingController.text='Your Number Is? \n{ -- }';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            Image.asset('assets/images/digit_round_animation.gif',height: Get.height*0.3),
           Padding(
             padding: const EdgeInsets.all(8.0 ),
             child: TextField(
               controller: textEditingController,
               textAlign: TextAlign.center,
               maxLines: 2,
               style: TextStyle(color: Colors.teal[200],fontWeight: FontWeight.bold,fontSize: 20),
               decoration: InputDecoration(
                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                 enabled: false,
                 filled: true,
                 fillColor: Colors.black
               ),
             ),
           ),
            Container(
              width: Get.width,
              height: Get.height * 0.5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Please select your number',style: TextStyle(fontSize: 16)),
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
          ],
        ),
      ),
    );
  }

  Widget number(String text) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 26,vertical: 16),
      ),
      child: Text(
        text,
        style: TextStyle(color: AppColors.btnTextColor, fontSize: 30, fontWeight: FontWeight.bold),
      ),
      onPressed: () {
        textEditingController.text='Your Number Is? \n{ $text }';
      },
    );
  }
}
