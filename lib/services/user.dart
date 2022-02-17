import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:last_digit/common/snack_bar.dart';
import 'package:last_digit/models/user_model.dart';

Future<void> addUser(UserModel userModel) async {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  try {
    await _firebaseFirestore.collection('users').doc(userModel.phoneNumber).set(
      {
        'first_name': userModel.firstName,
        'last_name': userModel.lastName,
        'city': userModel.city,
        'date': userModel.date,
        'phone_number': userModel.phoneNumber,
        'wallet_balance': userModel.walletBalance,
        'transactions': [
          {
            'amount': 0,
            'date': DateTime.now(),
            'isAdded': true,
          }
        ]
      },
    );
  } catch (e) {
    DisplaySnackBar(SnackBarMessageType.error, message: '$e');
  }
}

Future<void> updateUser(UserModel userModel) async {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  try {
    await _firebaseFirestore.collection('users').doc(userModel.phoneNumber).update(
      {
        'first_name': userModel.firstName,
        'last_name': userModel.lastName,
        'city': userModel.city,
        'date': userModel.date,
        'phone_number': userModel.phoneNumber,
        'wallet_balance': userModel.walletBalance,
        'transactions': [
          {
            'amount': 0,
            'date': DateTime.now(),
            'isAdded': true,
          }
        ]
      },
    ).whenComplete(() => DisplaySnackBar(SnackBarMessageType.success,
        message: 'Profile details updated successfully'));
  } catch (e) {
    DisplaySnackBar(SnackBarMessageType.error, message: '$e');
  }
}
