import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_colors.dart';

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
                child: Image.network(
                  'https://media-exp1.licdn.com/dms/image/C5103AQHcG-xyuzGuCw/profile-displayphoto-shrink_200_200/0/1580820190185?e=1646265600&v=beta&t=77PgpeE5T2CAIYp-59qNmSu0QVAiSJgT19x6xVWt9-o',
                  width: Get.width * 0.5,
                  errorBuilder: (context, error, stackTrace) =>
                      Image.asset('assets/images/profile_male.png'),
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
              style: TextStyle(fontSize: 16,color: Colors.pink),
            ),
            const SizedBox(height: 16.0),
            ListTile(
              title: Text('Edit Profile'),
              leading: Icon(Icons.edit),
              onTap: (){},
            ),
            ListDivider(),
            ListTile(
              title: Text('Wallet History'),
              leading: Icon(Icons.account_balance_wallet_outlined),
              onTap: (){},
            ),
            ListDivider(),
            ListTile(
              title: Text('Refer a Friend'),
              leading: Icon(Icons.share),
              onTap: (){},
            ),
            ListDivider(),
            ListTile(
              title: Text('Sign Out'),
              leading: Icon(Icons.logout),
              onTap: (){},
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
