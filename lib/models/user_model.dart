// To parse this JSON data, do
//
//     final userModel = userModelFromJson(jsonString);

import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  UserModel({
   required this.firstName,
   required this.lastName,
   required this.city,
   required this.date,
   required this.phoneNumber,
   required this.walletBalance,
   required this.transactions,
  });

    String firstName;
    String lastName;
    String city;
    DateTime date;
    String phoneNumber;
    int walletBalance;
    List<Transaction> transactions;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    firstName: json["first_name"],
    lastName: json["last_name"],
    city: json["city"],
    date: json["date"],
    phoneNumber: json["phone_number"],
    walletBalance: json["wallet_balance"],
    transactions: List<Transaction>.from(json["transactions"].map((x) => Transaction.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "first_name": firstName,
    "last_name": lastName,
    "city": city,
    "date": date,
    "phone_number": phoneNumber,
    "wallet_balance": walletBalance,
    "transactions": List<dynamic>.from(transactions.map((x) => x.toJson())),
  };
}

class Transaction {
  Transaction({
   required this.amount,
   required this.date,
   required this.isAdded,
  });

  int amount;
  String date;
  bool isAdded;

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    amount: json["amount"],
    date: json["date"],
    isAdded: json["isAdded"],
  );

  Map<String, dynamic> toJson() => {
    "amount": amount,
    "date": date,
    "isAdded": isAdded,
  };
}
