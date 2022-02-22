import 'dart:io';
import 'package:last_digit/helper/local_db_helper/my_all_contest.dart';
import 'package:last_digit/helper/local_db_helper/transaction.dart';
import 'package:last_digit/helper/local_db_helper/user_details.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DataBaseHelper {
  static DataBaseHelper? dataBaseHelper;
  static Database? _database;

  DataBaseHelper._createInstance();
  factory DataBaseHelper() {
    if (dataBaseHelper == null) {
      dataBaseHelper = DataBaseHelper._createInstance();
    }
    return dataBaseHelper!;
  }

  Future<Database> get database async{
    if(_database==null){
      _database=await initializeDatabase();
    }
    return _database!;
  }

 Future<Database> initializeDatabase()async{
    // Get the directory path for android and ios both
    Directory directory=await getApplicationDocumentsDirectory();
    String path=directory.path+'ls.db';

    // open/create database at give path
    var lsDatabase=await openDatabase(path,version: 1,onCreate: _createDb);
    return lsDatabase;
  }

  void _createDb(Database db, int newVersion) async {
    await db.execute('CREATE TABLE ${UserDetails.userDetails}(id INTEGER PRIMARY KEY AUTOINCREMENT,'
        '${UserDetails.colFirstName}TEXT,${UserDetails.colLastName}TEXT,'
        '${UserDetails.colCity}TEXT,${UserDetails.colDate}TEXT,${UserDetails.colPhoneNumber}TEXT'
        ',${UserDetails.colWalletBalance}INTEGER )');
    await db.execute(
        'CREATE TABLE ${TransactionDetail.transaction}(id INTEGER PRIMARY KEY AUTOINCREMENT'
        ',${TransactionDetail.colAmount}INTEGER,${TransactionDetail.colDate}TEXT,${TransactionDetail.colIsAdded}INTEGER)');
    await db.execute(
        'CREATE TABLE ${MyContestDetails.myContest}(id INTEGER PRIMARY KEY AUTOINCREMENT,'
        '${MyContestDetails.colEntryFees}INTEGER,${MyContestDetails.colIsLive}INTEGER,'
        '${MyContestDetails.colLeagueId}TEXT,${MyContestDetails.colSelectedNumber}INTEGER,'
        '${MyContestDetails.colTeam1}TEXT,${MyContestDetails.colTeam2}TEXT,'
        '${MyContestDetails.colWinningPrice}INTEGER,${MyContestDetails.colDate}TEXT,${MyContestDetails.colUserId}TEXT)');
  }


}
