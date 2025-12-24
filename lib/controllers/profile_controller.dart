import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../controllers/auth_controller.dart';
import '../utils/snackbar_helper.dart';

/// Profile Controller
/// Manages user profile operations
class ProfileController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final StorageService _storageService = Get.find<StorageService>();
  final AuthController _authController = Get.find<AuthController>();
  final ImagePicker _imagePicker = ImagePicker();

  // Observable state
  Rx<bool> isLoading = false.obs;

  /// Update user name
  Future<void> updateName(String newName) async {
    try {
      isLoading.value = true;

      final user = _authController.currentUserModel.value;
      if (user == null) {
        throw Exception('User not found');
      }

      final updatedUser = user.copyWith(name: newName);
      await _firestoreService.updateUser(updatedUser);
      await _authController.refreshUserData();

      SnackbarHelper.showSuccess(message: 'Name updated successfully');
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to update name');
    } finally {
      isLoading.value = false;
    }
  }

  /// Update phone number
  Future<void> updatePhoneNumber(String newPhoneNumber) async {
    try {
      isLoading.value = true;

      final user = _authController.currentUserModel.value;
      if (user == null) {
        throw Exception('User not found');
      }

      final updatedUser = user.copyWith(phoneNumber: newPhoneNumber);
      await _firestoreService.updateUser(updatedUser);
      await _authController.refreshUserData();

      SnackbarHelper.showSuccess(message: 'Phone number updated successfully');
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to update phone number');
    } finally {
      isLoading.value = false;
    }
  }

  /// Pick and upload profile image
  Future<void> pickAndUploadImage() async {
    try {
      isLoading.value = true;

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) {
        isLoading.value = false;
        return;
      }

      final userId = _authController.currentUser.value?.uid;
      if (userId == null) {
        throw Exception('User not logged in');
      }

      // Upload image
      final imageUrl = await _storageService.uploadProfileImage(
        userId,
        File(image.path),
      );

      // Update user profile
      final user = _authController.currentUserModel.value;
      if (user == null) {
        throw Exception('User not found');
      }

      final updatedUser = user.copyWith(profileImageUrl: imageUrl);
      await _firestoreService.updateUser(updatedUser);
      await _authController.refreshUserData();

      SnackbarHelper.showSuccess(message: 'Profile image updated successfully');
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to upload image');
    } finally {
      isLoading.value = false;
    }
  }
}

