import 'package:get_storage/get_storage.dart';
import 'package:last_digit/models/user_model.dart';

class LocalStorage {
  final userData = GetStorage();

  Future<void> saveUserDetails(UserModel userModel) async {
    userData.write('isUserLoggedIn', true);
    userData.write('first_name', userModel.firstName);
    userData.write('last_name', userModel.lastName);
    userData.write('city', userModel.city);
    userData.write('walletBalance', userModel.walletBalance);
  }
}
