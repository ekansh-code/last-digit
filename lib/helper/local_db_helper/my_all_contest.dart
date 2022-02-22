import 'package:last_digit/helper/local_db_helper/db_helper.dart';
import 'package:last_digit/models/my_contest.dart';
import 'package:sqflite/sqflite.dart';

class MyContestDetails {
  static const String myContest = 'my_contest'; // table name
  static const String colUserId = 'user_id';
  static const String colDate = 'date';
  static const String colEntryFees = 'entry_fees';
  static const String colIsLive = 'is_live';
  static const String colLeagueId = 'league_id';
  static const String colSelectedNumber = 'selected_number';
  static const String colTeam1 = 'team_1';
  static const String colTeam2 = 'team_2';
  static const String colWinningPrice = 'winning_price';

  DataBaseHelper _dataBaseHelper = DataBaseHelper();
  Future<List<Map<String, dynamic>>> fetchContest() async {
    Database db = await _dataBaseHelper.database;
    var result = await db.rawQuery('SELECT * FROM $myContest order by DSC');
    return result;
  }

  Future<int> insertContest(MyContest contest) async {
    Database db = await _dataBaseHelper.database;
    int result = await db.insert(myContest, contest.toMap());
    return result;
  }
}
