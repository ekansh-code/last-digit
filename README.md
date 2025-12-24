# Last Digit - Cricket Contest Game

A production-ready Flutter Android application for an analytics-based cricket contest game where users predict the last digit of inning scores.

## 🎯 App Overview

**Last Digit** is a cricket contest game where:
- Users join contests for cricket matches
- Each contest allows maximum 10 participants
- Each participant selects ONE digit (0-9)
- When an inning score's **LAST DIGIT** matches the selected digit, that user becomes the **WINNER**

## 🏗️ Architecture

- **Framework**: Flutter (latest stable)
- **State Management**: GetX
- **Backend**: Firebase
  - Authentication (Phone + OTP)
  - Cloud Firestore (Database)
  - Storage (Profile Images)
- **Architecture Pattern**: Clean Architecture
- **Platform**: Android (APK)

## 📁 Project Structure

```
lib/
├── controllers/          # GetX Controllers (State Management)
│   ├── admin_controller.dart
│   ├── auth_controller.dart
│   ├── contest_controller.dart
│   ├── match_controller.dart
│   ├── profile_controller.dart
│   └── wallet_controller.dart
├── models/              # Data Models
│   ├── contest_model.dart
│   ├── contest_participant_model.dart
│   ├── match_model.dart
│   ├── user_model.dart
│   └── wallet_transaction_model.dart
├── routes/              # App Routing
│   └── app_routes.dart
├── services/            # Business Logic Services
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── storage_service.dart
├── utils/               # Utilities
│   └── app_bindings.dart
├── views/               # UI Screens
│   ├── admin/
│   │   └── admin_dashboard_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── otp_verify_screen.dart
│   ├── contests/
│   │   ├── contest_list_screen.dart
│   │   ├── digit_selection_screen.dart
│   │   └── my_contests_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   └── profile/
│       └── profile_screen.dart
└── main.dart           # App Entry Point
```

## ✨ Features

### User Features
- ✅ Email/Password authentication
- ✅ Google Sign-In authentication
- ✅ Password reset functionality
- ✅ Wallet system with transaction history
- ✅ View live and upcoming cricket matches
- ✅ Join contests and select digits (0-9)
- ✅ Select inning (1st or 2nd)
- ✅ View all joined contests
- ✅ Profile management (name, phone, profile image)
- ✅ Real-time wallet balance updates

### Admin Features
- ✅ Admin dashboard
- ✅ View all users
- ✅ Add money to user wallets
- ✅ View all matches and contests
- ✅ View user contest history

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio / VS Code
- Firebase account
- Android device/emulator

### Installation

1. **Clone and Setup**
   ```bash
   cd /Users/rinkesh/Desktop/last_digit
   flutter pub get
   ```

2. **Firebase Setup**
   - Follow instructions in `SETUP_INSTRUCTIONS.md`
   - Add `google-services.json` to `android/app/`
   - Configure Firestore security rules (see `FIRESTORE_SECURITY_RULES.md`)

3. **Run the App**
   ```bash
   flutter run
   ```

4. **Build APK**
   ```bash
   # Debug APK
   flutter build apk --debug
   
   # Release APK
   flutter build apk --release
   ```

## 📱 Screens

1. **Login Screen** - Email/Password and Google Sign-In
2. **Home Screen** - List of matches (Live/Upcoming)
4. **Contest List** - All contests for a match
5. **Digit Selection** - Select digit (0-9) and inning
6. **My Contests** - User's joined contests
7. **Profile** - User profile and wallet management
8. **Admin Dashboard** - Admin-only features

## 🔐 Security

- Firestore security rules implemented
- Users can only access their own data
- Admin role-based access control
- Secure wallet transactions

## 📊 Database Structure

### Collections

- **users** - User profiles and wallet balances
- **matches** - Cricket match information
- **contests** - Contest details and selected digits
- **contest_participants** - User contest participation
- **wallet_transactions** - Transaction history

## 🛠️ Tech Stack

- **Flutter**: ^3.10.0
- **GetX**: ^4.6.6 (State Management & Routing)
- **Firebase Core**: ^3.6.0
- **Firebase Auth**: ^5.3.1
- **Cloud Firestore**: ^5.4.4
- **Firebase Storage**: ^12.3.4
- **Image Picker**: ^1.1.2
- **Intl**: ^0.19.0

## 📝 Important Notes

1. **Admin User Setup**: Create an admin user by setting `role: "admin"` in Firestore users collection
2. **Sample Data**: Create matches and contests in Firestore to test the app
3. **Authentication**: Email/Password and Google Sign-In must be enabled in Firebase Console
4. **Google Sign-In**: SHA-1 certificate fingerprint must be added in Google Cloud Console
5. **Phone Number**: Optional profile field, stored in Firestore only (not used for authentication)
4. **Security Rules**: Deploy Firestore security rules before production

## 📚 Documentation

- `SETUP_INSTRUCTIONS.md` - Complete setup guide
- `FIRESTORE_SECURITY_RULES.md` - Security rules documentation

## 🐛 Troubleshooting

See `SETUP_INSTRUCTIONS.md` for common issues and solutions.

## 📄 License

This project is private and proprietary.

## 👨‍💻 Development

Built with ❤️ using Flutter and Firebase.

---

**Ready to launch!** Follow the setup instructions to get started.
