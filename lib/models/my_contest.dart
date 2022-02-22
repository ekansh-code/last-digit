class MyContest {
  String? userId;
  DateTime? date;
  int? entryFees;
  bool? isLive;
  String? leagueId;
  int? selectedNumber;
  String? team1;
  String? team2;
  int? winningPrice;

  MyContest(
      {this.userId,
      this.date,
      this.entryFees,
      this.isLive,
      this.leagueId,
      this.selectedNumber,
      this.team1,
      this.team2,
      this.winningPrice});

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map["user_id"] = userId;
    map["date"] = date;
    map["entry_fees"] = entryFees;
    map["is_live"] = isLive;
    map["league_id"] = leagueId;
    map["selected_number"] = selectedNumber;
    map["team_1"] = team1;
    map["team_2"] = team2;
    map["winning_price"] = winningPrice;
    return map;
  }

  MyContest.fromMapObject(Map<String, dynamic> map) {
    userId = map["user_id"];
    date = map["date"];
    entryFees = map["entry_fees"];
    isLive = map["is_live"];
    leagueId = map["league_id"];
    selectedNumber = map["selected_number"];
    team1 = map["team_1"];
    team2 = map["team_2"];
    winningPrice = map["winning_price"];
  }
}
