import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:last_digit/common/snack_bar.dart';
import 'package:last_digit/constant/app_route.dart';
import 'package:last_digit/models/user_model.dart';
import 'package:last_digit/services/local_storage.dart';
import 'package:last_digit/services/user.dart';

class SIgnInSignUpController extends GetxController {
  TextEditingController phoneTextEditingController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  final LocalStorage _localStorage = LocalStorage();
  late final UserModel userModel;
  //Callback for when the user has already previously signed in with this phone number on this device
  late final PhoneVerificationCompleted verificationCompleted;

  //Listens for errors with verification, such as too many attempts
  late final PhoneVerificationFailed verificationFailed;

  //Callback for when the code is sent
  late final PhoneCodeSent codeSent;

  //will notify our app when an SMS auto-retrieval times out, if supported by the device, and is also able to provide the verification ID for our app.
  late final PhoneCodeAutoRetrievalTimeout codeAutoRetrievalTimeout;

  late String verificationId;
  RxString smsCode = RxString('');
  int? _forceResendingToken;
  bool isForceResend = false;
  RxBool isLoading = false.obs;
  RxBool otpResend = true.obs;
  FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  void onInit() {
    verificationCompleted = (PhoneAuthCredential phoneAuthCredential) async {
      print('${phoneAuthCredential.verificationId} [${phoneAuthCredential.smsCode}]');
      if (phoneAuthCredential.verificationId != null) {
        verificationId = phoneAuthCredential.verificationId!;
      }
      smsCode.value = phoneAuthCredential.smsCode ?? '';
    };

    verificationFailed = (FirebaseAuthException authException) {
      print('Phone number[+91 ----------] verification failed. Code: ${authException.code}.'
          ' Message: ${authException.message}');
    };

    //A resendToken is only supported on Android devices, iOS devices will always return a null value
    codeSent = (String verificationId, int? forceResendingToken) async {
      isLoading.value = false;
      this.verificationId = verificationId;
      _forceResendingToken = forceResendingToken;
      if (!isForceResend) Get.toNamed(AppRoutes.otpScreen);
      isForceResend = false;
    };

    codeAutoRetrievalTimeout = (String verificationId) {
      isLoading.value = false;
      print("verification code: " + verificationId);
      this.verificationId = verificationId;
    };
    super.onInit();
  }

  @override
  void onClose() {
    smsCode.close();
    super.onClose();
  }

  Future<void> verifyPhoneNumber({required String phoneNumber}) async {
    if (Get.focusScope != null) {
      Get.focusScope!.unfocus();
    }
    try {
      isLoading.value = true;
      await _firebaseAuth.verifyPhoneNumber(
          phoneNumber: '+91$phoneNumber',
          //timeout: const Duration(seconds: 60),
          verificationCompleted: verificationCompleted,
          verificationFailed: verificationFailed,
          codeSent: codeSent,
          codeAutoRetrievalTimeout: codeAutoRetrievalTimeout);
      // // first_name, last_name, phone_num, city
      // _user = UserModel('', '', phoneNumber, '');
    } catch (e) {
      DisplaySnackBar(SnackBarMessageType.error, message: '$e');
      isLoading.value = false;
    }
  }

  verifyCredential({required String smsCode}) {
    try {
      if (smsCode.length < 6) {
        DisplaySnackBar(SnackBarMessageType.warning, message: 'Please enter valid OTP');
        return;
      }
      isLoading.value = true;
      otpResend.value = false;
      AuthCredential authCredential =
          PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
      signInWithPhoneAuthCredential(authCredential);
    } catch (e) {
      DisplaySnackBar(SnackBarMessageType.error, message: 'Something went wrong\n$e');
      isLoading.value = false;
    }
  }

  void signInWithPhoneAuthCredential(AuthCredential phoneAuthCredential) async {
    try {
      final authCredential = await _firebaseAuth.signInWithCredential(phoneAuthCredential);
      if (authCredential.user != null) {
        userModel = UserModel(
            firstName: '',
            lastName: '',
            city: '',
            date: DateTime.now(),
            phoneNumber: phoneTextEditingController.text,
            walletBalance: 0,
            transactions: []);
        await addUser(userModel);// add user to fireStore
        _localStorage.saveUserDetails(userModel);
        isLoading.value = false;
        Get.offAllNamed(AppRoutes.homeScreen);
      } else {
        DisplaySnackBar(SnackBarMessageType.error, message: 'Please enter valid OTP');
        isLoading.value = false;
      }
    } on FirebaseAuthException catch (e) {
      DisplaySnackBar(SnackBarMessageType.error, message: 'Something went wrong\n$e');
      isLoading.value = false;
    }
  }

  void resendSmsCode({required String phoneNumber}) {
    try {
      otpResend.value = true;
      isForceResend = true;
      smsCode('');
      _firebaseAuth.verifyPhoneNumber(
        phoneNumber: '+91$phoneNumber',
        timeout: const Duration(seconds: 60),
        forceResendingToken: _forceResendingToken,
        verificationCompleted: verificationCompleted,
        verificationFailed: verificationFailed,
        codeSent: codeSent,
        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
      );
    } catch (e) {
      DisplaySnackBar(SnackBarMessageType.error, message: 'Something went wrong\n$e');
      isLoading.value = false;
    }
  }
}
