import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/views/auth/sign_in_sign_up_controller.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OtpScreen extends StatelessWidget {
  final SIgnInSignUpController sIgnInSignUpController = Get.put(SIgnInSignUpController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Verification'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset('assets/images/otp_screen.gif'),
              const SizedBox(height: 50.0),
              Text(
                'Please enter 6 digit otp here.',
                style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
              ),
              PinCodeTextField(
                appContext: context,
                length: 6,
                onChanged: (value) => {},
                controller: sIgnInSignUpController.otpController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 26.0),
              Obx(
                () => sIgnInSignUpController.isLoading.value
                    ? Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: () {
                          sIgnInSignUpController.verifyCredential(
                              smsCode: sIgnInSignUpController.otpController.text);
                        },
                        child: Text('SUBMIT')),
              ),
              Obx(
                () => Align(
                  alignment: Alignment.centerRight,
                  child: AbsorbPointer(
                    absorbing: sIgnInSignUpController.otpResend.value,
                    child: TextButton(
                        onPressed: () {
                          sIgnInSignUpController.resendSmsCode(
                              phoneNumber: sIgnInSignUpController.phoneTextEditingController.text);
                        },
                        child: Text('Resend OTP')),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
