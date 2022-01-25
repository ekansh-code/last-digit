import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:last_digit/constant/app_colors.dart';
import 'package:last_digit/views/auth/sign_in_sign_up_controller.dart';

class SignInPage extends StatelessWidget {
  SignInPage({Key? key}) : super(key: key);
  final SIgnInSignUpController sIgnInSignUpController = Get.put(SIgnInSignUpController());
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: sIgnInSignUpController.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 50.0),
                      child: SizedBox(
                        height: Get.height * 0.3,
                        child: Image.asset('assets/images/auth_screen_logo.png'),
                      ),
                    ),
                    TextFormField(
                      controller: sIgnInSignUpController.phoneTextEditingController,
                      maxLength: 10,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        labelStyle: TextStyle(color: Colors.black),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: AppColors.appColor),
                          borderRadius: BorderRadius.circular(25.0),
                        ),
                        prefixText: '+91 | ',
                        suffixIcon: Icon(
                          Icons.phone,
                          color: Colors.black,
                        ),
                        // suffixIconConstraints: BoxConstraints(),
                      ),
                      validator: (value) {
                        if (value == null || value == '' || value.length < 10) {
                          return 'Please enter valid Phone Number';
                        } else {
                          return null;
                        }
                      },
                    ),
                    const SizedBox(
                      height: 16.0,
                    ),
                    Obx(
                      () => sIgnInSignUpController.isLoading.value
                          ? Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              child: Text('CONTINUE'),
                              onPressed: () {
                                if (sIgnInSignUpController.formKey.currentState != null) {
                                  if (sIgnInSignUpController.formKey.currentState!.validate()) {
                                    sIgnInSignUpController.verifyPhoneNumber(
                                        phoneNumber:
                                            sIgnInSignUpController.phoneTextEditingController.text);
                                  }
                                }
                              },
                            ),
                    ),
                    const SizedBox(
                      height: 12.0,
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(
                            'Sign In  with Gmail',
                            style: TextStyle(color: Colors.black),
                          ),
                          Image.asset(
                            'assets/images/google.png',
                            width: 25,
                            height: 25,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
