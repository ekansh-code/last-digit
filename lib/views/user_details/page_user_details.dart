import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_colors.dart';
import 'package:last_digit/constant/app_route.dart';
import 'package:share_plus/share_plus.dart';

class UserDetailScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Details')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 12.0),
            Align(
              alignment: Alignment.center,
              child: ClipOval(
                child: CachedNetworkImage(
                  width: Get.width * 0.5,
                  imageUrl:
                      'https://media-exp1.licdn.com/dms/image/C5103AQHcG-xyuzGuCw/profile-displayphoto-shrink_200_200/0/1580820190185?e=1646265600&v=beta&t=77PgpeE5T2CAIYp-59qNmSu0QVAiSJgT19x6xVWt9-o',
                  errorWidget: (context, url, error) =>
                      Image.asset('assets/images/profile_male.png'),
                  placeholder: (context, url) => Image.asset('assets/images/profile_male.png'),
                ),
              ),
            ),
            const SizedBox(height: 6.0),
            Text(
              'Rinkesh Singh',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6.0),
            Text(
              'User Id:- 8866460020',
              style: TextStyle(fontSize: 16, color: Colors.pink),
            ),
            const SizedBox(height: 16.0),
            ListTile(
              title: Text('Edit Profile'),
              leading: Icon(Icons.edit),
              onTap: () => Get.toNamed(AppRoutes.editProfile),
            ),
            ListDivider(),
            ListTile(
              title: Text('Wallet History'),
              leading: Icon(Icons.account_balance_wallet_outlined),
              onTap: () => Get.toNamed(AppRoutes.walletHistory),
            ),
            ListDivider(),
            ListTile(
              title: Text('Refer a Friend'),
              leading: Icon(Icons.share),
              onTap: () {Share.share('check out my website https://flutter.dev.com');},
            ),
            ListDivider(),
            ListTile(
              title: Text('Sign Out'),
              leading: Icon(Icons.logout),
              onTap: () {},
            ),
            ListDivider(),
            Text('Version: 1.0.0')
          ],
        ),
      ),
    );
  }

  Widget ListDivider() {
    return Divider(
      thickness: 1.0,
      color: AppColors.appColorPink,
    );
  }
}
