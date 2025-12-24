import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

/// Authentication Service
/// Handles Firebase Authentication operations (Email/Password & Google Sign-In)
class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  // Current user stream
  Stream<User?> get currentUserStream => _auth.authStateChanges();

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Master Admin Email
  static const String masterAdminEmail = 'rinkeshs010@gmail.com';

  // Check if user is admin
  // Admin if: email == masterAdminEmail OR role == 'admin' in Firestore
  Future<bool> isAdmin() async {
    if (!isLoggedIn) return false;
    
    // Check if email matches master admin email
    final currentUserEmail = _auth.currentUser?.email;
    if (currentUserEmail == masterAdminEmail) {
      return true;
    }
    
    // Check Firestore role
    final user = await _firestoreService.getUser(currentUserId!);
    return user?.role == 'admin';
  }

  /// Sign up with email and password
  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(name);
        await userCredential.user!.reload();
      }

      // Create user document in Firestore
      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;
        final newUser = UserModel(
          id: userId,
          name: name,
          phoneNumber: '', // Optional, empty by default
          walletBalance: 0.0,
          profileImageUrl: userCredential.user!.photoURL,
          role: 'user',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _firestoreService.createUser(newUser);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      String errorMessage = _getAuthErrorMessage(e);
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to sign up: ${e.toString()}');
    }
  }

  /// Sign in with email and password
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document if doesn't exist (for existing Firebase Auth users)
      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;
        final existingUser = await _firestoreService.getUser(userId);

        if (existingUser == null) {
          final newUser = UserModel(
            id: userId,
            name: userCredential.user!.displayName ?? userCredential.user!.email ?? 'User',
            phoneNumber: '', // Optional, empty by default
            walletBalance: 0.0,
            profileImageUrl: userCredential.user!.photoURL,
            role: 'user',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          await _firestoreService.createUser(newUser);
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      String errorMessage = _getAuthErrorMessage(e);
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to sign in: ${e.toString()}');
    }
  }

  /// Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception('Google sign in was cancelled');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      // Create user document if doesn't exist
      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;
        final existingUser = await _firestoreService.getUser(userId);

        if (existingUser == null) {
          final newUser = UserModel(
            id: userId,
            name: userCredential.user!.displayName ?? googleUser.displayName ?? 'User',
            phoneNumber: '', // Optional, empty by default
            walletBalance: 0.0,
            profileImageUrl: userCredential.user!.photoURL ?? googleUser.photoUrl,
            role: 'user',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          await _firestoreService.createUser(newUser);
        } else {
          // Update profile image if available and not set
          if (existingUser.profileImageUrl == null &&
              userCredential.user!.photoURL != null) {
            final updatedUser = existingUser.copyWith(
              profileImageUrl: userCredential.user!.photoURL,
            );
            await _firestoreService.updateUser(updatedUser);
          }
        }
      }

      return userCredential;
    } catch (e) {
      throw Exception('Failed to sign in with Google: ${e.toString()}');
    }
  }

  /// Get user-friendly error message from Firebase Auth exception
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email. Please sign up first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Please sign in instead.';
      case 'invalid-email':
        return 'Invalid email address. Please check and try again.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      Get.offAllNamed('/login');
    } catch (e) {
      throw Exception('Failed to sign out: ${e.toString()}');
    }
  }

  /// Get current user model
  Future<UserModel?> getCurrentUserModel() async {
    if (!isLoggedIn) return null;
    return await _firestoreService.getUser(currentUserId!);
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      String errorMessage = _getAuthErrorMessage(e);
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to reset password: ${e.toString()}');
    }
  }
}
