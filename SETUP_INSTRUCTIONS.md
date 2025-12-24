# Last Digit - Setup Instructions

## Prerequisites

1. Flutter SDK (latest stable version)
2. Android Studio / VS Code with Flutter extensions
3. Firebase account
4. Android device or emulator

## Step 1: Firebase Setup

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: `last-digit` (or your preferred name)
4. Follow the setup wizard

### 1.2 Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click **Get Started**
3. Enable **Email/Password** authentication (Sign-in method > Email/Password > Enable)
4. Enable **Google** authentication (Sign-in method > Google > Enable)
   - Add your project's support email
   - Save the configuration

### 1.3 Create Firestore Database

1. Go to **Firestore Database**
2. Click **Create Database**
3. Choose **Start in test mode** (we'll add security rules later)
4. Select your preferred location

### 1.4 Enable Storage

1. Go to **Storage**
2. Click **Get Started**
3. Start in test mode
4. Choose your preferred location

### 1.5 Add Android App to Firebase

1. In Firebase Console, click the Android icon
2. Register your app:
   - **Package name**: `com.last_digit.last_digit` (check `android/app/build.gradle.kts` for exact package name)
   - **App nickname**: Last Digit (optional)
   - **Debug signing certificate SHA-1**: (Get it using: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`)
3. Download `google-services.json`
4. Place it in `android/app/google-services.json` (replace if exists)

### 1.6 Configure Google Sign-In (Required for Google Authentication)

1. In Firebase Console, go to **Project Settings** > **Your apps**
2. Under Android app, copy the **SHA-1 certificate fingerprint**
3. Go to [Google Cloud Console](https://console.cloud.google.com/)
4. Select your Firebase project
5. Go to **APIs & Services** > **Credentials**
6. Find your OAuth 2.0 Client ID for Android
7. Add the SHA-1 fingerprint if not already added

### 1.7 Add Security Rules

1. Go to **Firestore Database** > **Rules**
2. Copy the rules from `FIRESTORE_SECURITY_RULES.md`
3. Paste and **Publish**

## Step 2: Flutter Setup

### 2.1 Install Dependencies

```bash
cd /Users/rinkesh/Desktop/last_digit
flutter pub get
```

### 2.2 Verify Firebase Configuration

Ensure `google-services.json` is in `android/app/` directory.

### 2.3 Update Android Configuration

The `android/app/build.gradle.kts` should already have:
- Google Services plugin
- Firebase dependencies

If not, ensure these are present:

```kotlin
plugins {
    id("com.google.gms.google-services")
    // ... other plugins
}
```

## Step 3: Create Admin User

### Option 1: Using Firebase Console

1. First, create a user account using Email/Password in Firebase Console > Authentication
2. Go to **Firestore Database**
3. Create a document in `users` collection
4. Set the document ID to the Firebase Auth UID (from Authentication tab)
5. Set fields:
   ```json
   {
     "id": "YOUR_USER_ID",
     "name": "Admin",
     "phoneNumber": null,
     "walletBalance": 0.0,
     "role": "admin",
     "createdAt": "2024-01-01T00:00:00Z",
     "updatedAt": "2024-01-01T00:00:00Z"
   }
   ```

### Option 2: Using the App

1. Sign up with email/password or Google Sign-In
2. Note your user ID from Firebase Console > Authentication
3. Update the user document in Firestore to set `role: "admin"`

## Step 4: Run the App

### 4.1 Check Connected Devices

```bash
flutter devices
```

### 4.2 Run on Android

```bash
flutter run
```

Or use Android Studio / VS Code run button.

## Step 5: Build APK

### 5.1 Debug APK

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

### 5.2 Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### 5.3 App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## Step 6: Testing

### 6.1 Test Authentication

1. Test Email/Password sign up and sign in
2. Test Google Sign-In
3. Test password reset functionality
4. Verify user session persists after app restart

### 6.2 Test User Flow

1. Login as regular user
2. View matches
3. Join a contest
4. Select digit
5. Check wallet balance

### 6.3 Test Admin Flow

1. Login as admin user
2. Access admin dashboard
3. View all users
4. Add money to user wallet
5. View matches and contests

## Step 7: Create Sample Data

### 7.1 Create a Match

Use Firebase Console or create a script:

```javascript
// In Firestore Console, create document in 'matches' collection
{
  "id": "match_001",
  "team1": "India",
  "team2": "Australia",
  "matchDate": "2024-12-25T14:00:00Z",
  "status": "upcoming",
  "createdAt": "2024-01-01T00:00:00Z"
}
```

### 7.2 Create a Contest

```javascript
// In Firestore Console, create document in 'contests' collection
{
  "id": "contest_001",
  "matchId": "match_001",
  "entryFee": 100.0,
  "totalSlots": 10,
  "selectedDigits": [],
  "status": "open",
  "createdAt": "2024-01-01T00:00:00Z"
}
```

## Troubleshooting

### Issue: Firebase not initialized

**Solution**: Ensure `google-services.json` is in `android/app/` and run `flutter clean && flutter pub get`

### Issue: Email/Password authentication not working

**Solution**: 
- Check if Email/Password auth is enabled in Firebase Console
- Verify email format is correct
- Check password requirements (minimum 6 characters)
- Check Firebase Console logs for errors

### Issue: Google Sign-In not working

**Solution**: 
- Verify Google Sign-In is enabled in Firebase Console
- Check SHA-1 certificate fingerprint is added in Google Cloud Console
- Ensure `google-services.json` is correctly placed
- Check if Google Play Services is available on the device

### Issue: Build errors

**Solution**: 
```bash
flutter clean
flutter pub get
cd android && ./gradlew clean && cd ..
flutter build apk
```

### Issue: Permission denied errors

**Solution**: Check Firestore security rules and ensure they're published

## Production Checklist

- [ ] Update Firestore security rules for production
- [ ] Set up proper error logging (Firebase Crashlytics)
- [ ] Configure app signing for release builds
- [ ] Add analytics (Firebase Analytics)
- [ ] Test on multiple devices
- [ ] Set up Cloud Functions for critical operations (wallet updates)
- [ ] Configure proper backup strategy
- [ ] Set up monitoring and alerts

## Support

For issues or questions, check:
- Flutter documentation: https://flutter.dev/docs
- Firebase documentation: https://firebase.google.com/docs
- GetX documentation: https://pub.dev/packages/get

