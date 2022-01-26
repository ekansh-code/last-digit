import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.focusScope?.unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Edit Profile Details'),
        ),
        body: Form(
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              TextFormField(
                decoration:
                    InputDecoration(labelText: 'First Name*', hintText: 'Enter your first name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration:
                    InputDecoration(labelText: 'Last Name*', hintText: 'Enter your last name'),
              ),
              const SizedBox(height: 16),
              TextField(
                readOnly: true,
                decoration: InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(labelText: 'City', hintText: 'Enter your city name'),
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: () {},
                child: Text('SUBMIT'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
