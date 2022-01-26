import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_route.dart';
import 'package:last_digit/views/home/tab_view/all_contest/page_all_contest.dart';
import 'package:last_digit/views/home/tab_view/my_contest/page_my_contest.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Hello Rinkesh'),
          automaticallyImplyLeading: false,
          actions: [
            TextButton.icon(
              onPressed: () =>Get.toNamed(AppRoutes.walletHistory),
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: Text(
                '500',
                style: TextStyle(color: Colors.green, fontSize: 16.0, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              constraints: BoxConstraints(),
              onPressed: () => Get.toNamed(AppRoutes.userDetail),
              icon: Icon(Icons.person_rounded),
            ),
            IconButton(
              constraints: BoxConstraints(),
              onPressed: () {Share.share('check out my website https://flutter.dev.com');},
              icon: Icon(Icons.share_outlined),
            ),
          ],
          bottom: TabBar(
            indicatorColor: Colors.black,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            tabs: [
              Tab(text: 'All Contest'),
              Tab(text: 'My Contest'),
            ],
          ),
          backgroundColor: Color(0xFFFFEBEE),
        ),
        body: TabBarView(
          children: [
            AllContestScreen(),
            MyContestScreen(),
          ],
        ),
      ),
    );
  }
}
