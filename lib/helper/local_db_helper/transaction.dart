import 'package:last_digit/helper/local_db_helper/db_helper.dart';
import 'package:last_digit/models/user_model.dart';
import 'package:sqflite/sqflite.dart';

class TransactionDetail {
  //transactions
  static const String transaction = 'transaction';
  static const String colAmount = 'amount';
  static const String colDate = 'date';
  static const String colIsAdded = 'is_added';

  DataBaseHelper _dataBaseHelper = DataBaseHelper();
  Future<List<Map<String, dynamic>>> fetchTransaction() async {
    Database db = await _dataBaseHelper.database;
    var result = await db.rawQuery('SELECT * FROM $transaction order by DSC');
    return result;
  }

  Future<int> insertTransaction(Transactions trs) async {
    Database db = await _dataBaseHelper.database;
    int result = await db.insert(transaction, trs.toMap());
    return result;
  }
}