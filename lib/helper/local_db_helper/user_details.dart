import 'package:last_digit/helper/local_db_helper/db_helper.dart';
import 'package:last_digit/models/user_model.dart';
import 'package:sqflite/sqflite.dart';

class UserDetails {
  static const String userDetails = 'user_details'; // table name
  static const String colFirstName = 'first_name';
  static const String colLastName = 'last_name';
  static const String colCity = 'city';
  static const String colDate = 'date';
  static const String colPhoneNumber = 'phone_number';
  static const String colWalletBalance = 'wallet_balance';

  DataBaseHelper _dataBaseHelper = DataBaseHelper();
  Future<List<Map<String, dynamic>>> fetchUserDetails() async {
    Database db = await _dataBaseHelper.database;
    var result = await db.rawQuery('SELECT * FROM $userDetails');
    return result;
  }

  Future<int> insertUpdateUserDetail(UserModel userModel) async {
    Database db = await _dataBaseHelper.database;
    int result = await db.insert(userDetails, userModel.toMap());
    return result;
  }
}
