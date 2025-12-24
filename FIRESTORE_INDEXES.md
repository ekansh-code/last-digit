# Firestore Indexes Required

This document lists all Firestore composite indexes required for the Last Digit app.

## Required Indexes

### 1. contest_participants Collection

**Index Name**: `contest_participants_userId_joinedAt`

**Fields**:
- `userId` (Ascending)
- `joinedAt` (Descending)

**Purpose**: Used to query all contests joined by a user, ordered by join date (newest first).

**Query**: 
```dart
.collection('contest_participants')
.where('userId', isEqualTo: userId)
.orderBy('joinedAt', descending: true)
```

**How to Create**:

1. **Automatic (Recommended)**: 
   - When you run the app and this query is executed, Firestore will show an error with a direct link
   - Click the link in the error message to create the index automatically
   - Example link format: `https://console.firebase.google.com/v1/r/project/.../firestore/indexes?create_composite=...`

2. **Manual**:
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Select your project
   - Go to **Firestore Database** > **Indexes** tab
   - Click **Create Index**
   - Collection ID: `contest_participants`
   - Add fields:
     - Field: `userId`, Order: Ascending
     - Field: `joinedAt`, Order: Descending
   - Click **Create**

## Index Creation Status

After creating the index, it may take a few minutes to build. You can check the status in Firebase Console > Firestore > Indexes.

## Troubleshooting

### Error: "The query requires an index"

**Solution**: 
1. Check the error message for the index creation link
2. Click the link to create the index automatically
3. Wait for the index to build (usually 1-5 minutes)
4. Refresh the app

### Index is building but query still fails

**Solution**:
- Wait a few more minutes for the index to complete building
- Check the index status in Firebase Console
- Ensure the index fields match exactly (userId + joinedAt)

### Multiple index errors

**Solution**:
- Create each index one by one
- Wait for each index to complete before testing
- Check the error message for the specific index link

## Testing

After creating the index:
1. Wait for the index to complete building (status: "Enabled")
2. Restart the app
3. Navigate to "My Contests" screen
4. The query should work without errors

## Notes

- Indexes are free for Firestore (Spark plan)
- Index creation is automatic when you click the error link
- Indexes are required for queries that filter and order by different fields
- Single-field queries don't require indexes

---

**Last Updated**: After implementing getUserContests query

