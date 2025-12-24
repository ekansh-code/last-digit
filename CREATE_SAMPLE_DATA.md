# Create Sample Data

Use this guide to create sample data in Firestore for testing the app.

## Option 1: Using Firebase Console

### 1. Create a Match

1. Go to Firestore Database
2. Click "Start collection" or select "matches" collection
3. Add document with ID: `match_001` (or auto-generate)
4. Add fields:

```json
{
  "id": "match_001",
  "team1": "India",
  "team2": "Australia",
  "matchDate": "2024-12-25T14:00:00Z",
  "status": "upcoming",
  "createdAt": "2024-01-01T00:00:00Z"
}
```

**Field Types:**
- `id`: string
- `team1`: string
- `team2`: string
- `matchDate`: timestamp (or string)
- `status`: string ("upcoming", "live", "completed")
- `createdAt`: timestamp (or string)

### 2. Create a Contest

1. Select "contests" collection
2. Add document with ID: `contest_001`
3. Add fields:

```json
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

**Field Types:**
- `id`: string
- `matchId`: string (reference to match)
- `entryFee`: number
- `totalSlots`: number (always 10)
- `selectedDigits`: array of numbers (empty initially)
- `status`: string ("open", "full", "closed", "completed")
- `createdAt`: timestamp (or string)

### 3. Create Live Match (Optional)

For testing live matches:

```json
{
  "id": "match_002",
  "team1": "England",
  "team2": "South Africa",
  "matchDate": "2024-01-15T10:00:00Z",
  "status": "live",
  "team1Score": 245,
  "team2Score": 0,
  "team1Wickets": 3,
  "team2Wickets": 0,
  "currentInning": 1,
  "currentInningScore": 5,
  "createdAt": "2024-01-01T00:00:00Z"
}
```

## Option 2: Using Firebase Admin SDK (Advanced)

If you have Firebase Admin SDK set up, you can use this script:

```javascript
const admin = require('firebase-admin');
const serviceAccount = require('./path-to-service-account.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

// Create a match
async function createMatch() {
  const matchData = {
    id: 'match_001',
    team1: 'India',
    team2: 'Australia',
    matchDate: admin.firestore.Timestamp.fromDate(new Date('2024-12-25T14:00:00Z')),
    status: 'upcoming',
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  };
  
  await db.collection('matches').doc('match_001').set(matchData);
  console.log('Match created!');
}

// Create a contest
async function createContest() {
  const contestData = {
    id: 'contest_001',
    matchId: 'match_001',
    entryFee: 100.0,
    totalSlots: 10,
    selectedDigits: [],
    status: 'open',
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  };
  
  await db.collection('contests').doc('contest_001').set(contestData);
  console.log('Contest created!');
}

// Run
createMatch().then(() => createContest());
```

## Option 3: Using Flutter App (After Login)

Once you have admin access, you can create matches and contests through the admin dashboard (if you add that feature) or use Firebase Console.

## Testing Checklist

- [ ] Create at least 2-3 matches (mix of upcoming and live)
- [ ] Create at least 2-3 contests for each match
- [ ] Test with different entry fees (50, 100, 200)
- [ ] Create an admin user (set role: "admin" in users collection)
- [ ] Test phone authentication
- [ ] Test joining contests
- [ ] Test wallet transactions

## Notes

- Match dates should be in the future for "upcoming" status
- Match dates should be in the past or current for "live" status
- Contest `selectedDigits` array should be empty initially
- Contest `status` should be "open" for new contests
- User documents are created automatically on first login

