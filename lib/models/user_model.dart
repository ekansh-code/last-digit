class UserModel {
  UserModel({
    required this.firstName,
    required this.lastName,
    required this.city,
    required this.date,
    required this.phoneNumber,
    required this.walletBalance,
    this.transactions,
  });
  UserModel.withId(this.id, this.firstName, this.lastName, this.city, this.date, this.phoneNumber,
      this.walletBalance,
      [this.transactions]);

  int? id;
  String firstName = '';
  String lastName = '';
  String city = '';
  DateTime date = DateTime.now();
  String phoneNumber = '';
  int walletBalance = 0;
  List<Transactions>? transactions;

  // Convert UserObject to Map object
  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map["first_name"] = firstName;
    map["last_name"] = lastName;
    map["city"] = city;
    map["date"] = date;
    map["phone_number"] = phoneNumber;
    map["wallet_balance"] = walletBalance;
    return map;
  }

  UserModel.fromMapObject(Map<String, dynamic> map) {
    firstName = map["first_name"];
    lastName = map["last_name"];
    city = map["city"];
    date = map["date"];
    phoneNumber = map["phone_number"];
    walletBalance = map["wallet_balance"];
  }
}

class Transactions {
  Transactions({
    required this.amount,
    required this.date,
    required this.isAdded,
  });

  int amount = 0;
  DateTime date = DateTime.now();
  bool? isAdded;

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map["amount"] = amount;
    map["date"] = date;
    map["isAdded"] = isAdded;
    return map;
  }

  Transactions.fromMapObject(Map<String, dynamic> map) {
    amount = map["amount"];
    date = map["map"];
    isAdded = map["isAdded"];
  }
}
