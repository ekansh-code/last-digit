import 'package:flutter/material.dart';
import 'package:last_digit/constant/app_colors.dart';

class WalletHistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Wallet History'),
      ),
      body: ListView.builder(
        itemCount: 10,
        padding: const EdgeInsets.all(16.0),
        itemBuilder: (context, index) {
          return Card(
            elevation: 3.0,
            shadowColor: AppColors.appColor,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deposit',
                        style: AddOrWithdrawStyle(true),
                      ),
                      const SizedBox(height: 8.0),
                      Text('15-06-2021', style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.add, color: Colors.green),
                      Text(
                        '50',
                        style: AddOrWithdrawStyle(true),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  TextStyle AddOrWithdrawStyle(bool isDeposit) {
    return TextStyle(color: isDeposit ? Colors.green : Colors.red, fontWeight: FontWeight.bold);
  }
}
