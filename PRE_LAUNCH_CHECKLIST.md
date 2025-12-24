# Pre-Launch Checklist

Use this checklist to ensure everything is ready before launching the app.

## 🔥 Firebase Setup

- [ ] Firebase project created
- [ ] Phone Authentication enabled
- [ ] Firestore database created
- [ ] Storage enabled
- [ ] `google-services.json` added to `android/app/`
- [ ] Firestore security rules deployed
- [ ] Test phone numbers added (for development)

## 👤 Admin User

- [ ] Admin user created in Firestore
- [ ] User role set to "admin"
- [ ] Admin can login successfully
- [ ] Admin dashboard accessible

## 📊 Sample Data

- [ ] At least 2-3 matches created
- [ ] At least 2-3 contests created per match
- [ ] Mix of "upcoming" and "live" matches
- [ ] Different entry fees tested (50, 100, 200)

## 🧪 Testing

### Authentication
- [ ] Phone number login works
- [ ] OTP verification works
- [ ] User session persists
- [ ] Logout works correctly

### User Flow
- [ ] Home screen shows matches
- [ ] Can view contest list for a match
- [ ] Can select digit (0-9)
- [ ] Can select inning (1st/2nd)
- [ ] Can join contest
- [ ] Wallet balance updates correctly
- [ ] Transaction appears in history
- [ ] Can view "My Contests"
- [ ] Profile screen works
- [ ] Can update name
- [ ] Can update phone number
- [ ] Can upload profile image

### Admin Flow
- [ ] Admin dashboard accessible
- [ ] Can view all users
- [ ] Can add money to user wallet
- [ ] Can view all matches
- [ ] Can view all contests

### Wallet System
- [ ] Wallet balance displays correctly
- [ ] Debit on contest join works
- [ ] Credit by admin works
- [ ] Transaction history shows correctly
- [ ] Insufficient balance error works

## 🎨 UI/UX

- [ ] No overflow errors
- [ ] Loading indicators work
- [ ] Empty states display correctly
- [ ] Error messages show properly
- [ ] Navigation works smoothly
- [ ] Bottom navigation works
- [ ] All screens responsive

## 🔒 Security

- [ ] Firestore security rules deployed
- [ ] Users can only access their data
- [ ] Admin has full access
- [ ] Wallet updates are secure
- [ ] No unauthorized access possible

## 📱 Build & Deploy

- [ ] App builds without errors
- [ ] Debug APK builds successfully
- [ ] Release APK builds successfully
- [ ] App runs on physical device
- [ ] App runs on emulator
- [ ] No crashes on startup
- [ ] No crashes during normal use

## 📝 Documentation

- [ ] README.md reviewed
- [ ] SETUP_INSTRUCTIONS.md reviewed
- [ ] Security rules documented
- [ ] Sample data guide available

## 🚀 Production Readiness

- [ ] Error logging configured (optional)
- [ ] Analytics configured (optional)
- [ ] Crash reporting configured (optional)
- [ ] App signing configured for release
- [ ] Version number updated
- [ ] App icon set (if needed)
- [ ] Splash screen set (if needed)

## ✅ Final Checks

- [ ] All dependencies installed (`flutter pub get`)
- [ ] No linting errors (`flutter analyze`)
- [ ] Code formatted (`dart format .`)
- [ ] All tests pass (if any)
- [ ] Performance acceptable
- [ ] Memory leaks checked
- [ ] Battery usage acceptable

## 🎯 Launch

Once all items are checked:

1. Build release APK: `flutter build apk --release`
2. Test release APK thoroughly
3. Deploy to Play Store (if applicable)
4. Monitor for issues
5. Gather user feedback

---

**Status**: Ready to launch when all items are checked ✅

