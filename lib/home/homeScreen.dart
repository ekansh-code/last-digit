import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:last_digit/constant/app_colors.dart';
import 'package:last_digit/home/tab_view/all_contest/page_all_contest.dart';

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
              onPressed: () {},
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: Text('500',style: TextStyle(color: Colors.green[900],fontSize: 16.0,fontWeight: FontWeight.bold),),
            ),
            IconButton(
              constraints: BoxConstraints(),
              onPressed: () {},
              icon: Icon(Icons.settings),
            ),
            IconButton(
              constraints: BoxConstraints(),
              onPressed: () {},
              icon: Icon(Icons.share_outlined),
            ),
          ],
          bottom: TabBar(
            indicatorColor: Colors.black,
            labelStyle: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),
            tabs: [
              Tab(text: 'All Contest'),
              Tab(text: 'My Contest (Live)'),
            ],
          ),
          backgroundColor: AppColors.appColor,
        ),
        body: TabBarView(
          children: [
            AllContestScreen(),
            Text('2'),
          ],
        ),
      ),
    );
  }
}
