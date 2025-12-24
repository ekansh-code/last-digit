# Firestore Security Rules

Copy and paste these rules into your Firebase Console > Firestore > Rules section.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Helper function to get current user ID
    function getUserId() {
      return request.auth.uid;
    }
    
    // Helper function to check if user is admin
    // Note: Master admin email check (rinkeshs010@gmail.com) is handled in the app code
    // This rule checks Firestore role field
    function isAdmin() {
      return isAuthenticated() && 
             get(/databases/$(database)/documents/users/$(getUserId())).data.role == 'admin';
    }
    
    // Helper function to check if user owns the resource
    function isOwner(userId) {
      return isAuthenticated() && getUserId() == userId;
    }
    
    // ==================== USERS COLLECTION ====================
    match /users/{userId} {
      // Users can read their own data
      allow read: if isOwner(userId);
      
      // Users can update their own data (except wallet balance and role)
      allow update: if isOwner(userId) && 
                     !('walletBalance' in request.resource.data.diff(resource.data)) &&
                     !('role' in request.resource.data.diff(resource.data));
      
      // Only admins can update wallet balance and role
      allow update: if isAdmin();
      
      // Users can create their own document on first login
      allow create: if isOwner(userId);
      
      // Admins can read all users
      allow read: if isAdmin();
    }
    
    // ==================== MATCHES COLLECTION ====================
    match /matches/{matchId} {
      // Anyone authenticated can read matches
      allow read: if isAuthenticated();
      
      // Only admins can create/update/delete matches
      allow create, update, delete: if isAdmin();
    }
    
    // ==================== CONTESTS COLLECTION ====================
    match /contests/{contestId} {
      // Anyone authenticated can read contests
      allow read: if isAuthenticated();
      
      // Only admins can create/update/delete contests
      allow create, update, delete: if isAdmin();
    }
    
    // ==================== CONTEST PARTICIPANTS COLLECTION ====================
    match /contest_participants/{participantId} {
      // Users can read their own participants
      allow read: if isAuthenticated() && 
                   resource.data.userId == getUserId();
      
      // Users can read all participants (to see contest status)
      allow read: if isAuthenticated();
      
      // Users can create their own participant record
      allow create: if isAuthenticated() && 
                     request.resource.data.userId == getUserId();
      
      // Only admins can update/delete participants
      allow update, delete: if isAdmin();
    }
    
    // ==================== WALLET TRANSACTIONS COLLECTION ====================
    match /wallet_transactions/{transactionId} {
      // Users can read their own transactions
      allow read: if isAuthenticated() && 
                   resource.data.userId == getUserId();
      
      // System can create transactions (via server or admin)
      allow create: if isAuthenticated();
      
      // Only admins can update/delete transactions
      allow update, delete: if isAdmin();
    }
  }
}
```

## Important Notes:

1. **Master Admin**: The email `rinkeshs010@gmail.com` is hardcoded as master admin in the app. This email automatically gets admin access regardless of Firestore role field.

2. **Admin Verification**: Admin access is granted if:
   - Email == `rinkeshs010@gmail.com` (checked in app code)
   - OR Firestore `users/{userId}` document has `role: "admin"` (checked in app code and security rules)

3. **Wallet Balance Updates**: Only admins can directly update wallet balances. Users can only debit through the contest joining process (which should be handled server-side in production).

4. **Match & Contest Creation**: Only admins can create/update/delete matches and contests. All authenticated users can read them.

5. **Role Management**: Only admins can change user roles. Users cannot modify their own role.

6. **Transaction Creation**: Authenticated users can create transactions, but wallet balance updates should be atomic operations handled carefully.

7. **Testing**: Test these rules thoroughly in Firebase Console > Firestore > Rules > Rules Playground before deploying to production.

8. **Production Recommendation**: For production, consider using Cloud Functions for critical operations like wallet debits to ensure atomicity and prevent race conditions.

