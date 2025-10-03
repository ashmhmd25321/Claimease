# Firebase Setup Guide for ClaimEase+

This guide will walk you through setting up Firebase for your ClaimEase+ project.

## Prerequisites

1. A Google account
2. Flutter SDK installed
3. Android Studio / Xcode for platform-specific setup

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: `claimease-plus` (or your preferred name)
4. Enable Google Analytics (optional)
5. Choose or create a Google Analytics account
6. Click "Create project"

## Step 2: Add Android App

1. In your Firebase project, click "Add app" and select Android
2. Enter package name: `com.example.claim_ease`
3. Enter app nickname: `ClaimEase Android`
4. Enter debug signing certificate SHA-1 (optional for development)
   - Get SHA-1: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
5. Click "Register app"
6. Download `google-services.json` and replace the template file at:
   - `android/app/google-services.json`

## Step 3: Add iOS App

1. In your Firebase project, click "Add app" and select iOS
2. Enter bundle ID: `com.example.claimEase`
3. Enter app nickname: `ClaimEase iOS`
4. Enter App Store ID (optional)
5. Click "Register app"
6. Download `GoogleService-Info.plist` and replace the template file at:
   - `ios/Runner/GoogleService-Info.plist`

## Step 4: Configure Firebase Services

### Enable Authentication
1. In Firebase Console, go to "Authentication" > "Sign-in method"
2. Enable "Email/Password" provider
3. Enable "Google" provider (optional)
4. Configure OAuth consent screen if using Google Sign-In

### Enable Firestore Database
1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select a location for your database
5. Click "Done"

### Set up Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own user document
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Users can read/write their own claims
    match /claims/{claimId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

## Step 5: Update Configuration Files

Replace the placeholder values in your configuration files:

### android/app/google-services.json
- Replace `YOUR_PROJECT_NUMBER` with your Firebase project number
- Replace `your-firebase-project-id` with your actual project ID
- Replace `YOUR_ANDROID_APP_ID` with your Android app ID
- Replace `YOUR_API_KEY` with your Android API key
- Replace `YOUR_OAUTH_CLIENT_ID` with your OAuth client ID
- Replace `YOUR_WEB_CLIENT_ID` with your web client ID

### ios/Runner/GoogleService-Info.plist
- Replace `YOUR_IOS_API_KEY` with your iOS API key
- Replace `YOUR_PROJECT_NUMBER` with your Firebase project number
- Replace `your-firebase-project-id` with your actual project ID
- Replace `YOUR_IOS_APP_ID` with your iOS app ID

## Step 6: Update iOS Bundle Identifier

Update the bundle identifier in `ios/Runner.xcodeproj` to match what you used in Firebase:
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner project
3. Go to Build Settings
4. Update "Product Bundle Identifier" to `com.example.claimEase`

## Step 7: Test Firebase Connection

Run the app and check the console for Firebase initialization messages:
```bash
flutter run
```

You should see:
```
Firebase initialization successful
```

If you see an error, check:
1. Configuration files are in the correct locations
2. Bundle ID/Package name matches Firebase configuration
3. Firebase services are enabled in the console

## Step 8: Firebase Features Available

Your app now has access to:
- **Firebase Authentication**: User sign-up, sign-in, password reset
- **Cloud Firestore**: Real-time database for claims and user data
- **Offline Support**: Automatic offline caching and sync
- **Security Rules**: Database security and access control

## Troubleshooting

### Common Issues:

1. **"Default Firebase app not found"**
   - Ensure `google-services.json` and `GoogleService-Info.plist` are in correct locations
   - Check bundle ID/package name matches Firebase configuration

2. **"Firebase project not found"**
   - Verify project ID in configuration files
   - Check Firebase project is active and not deleted

3. **"Permission denied"**
   - Check Firestore security rules
   - Ensure user is authenticated before accessing data

4. **Build errors on Android**
   - Run `flutter clean && flutter pub get`
   - Ensure Google Services plugin is properly configured

5. **Build errors on iOS**
   - Open `ios/Runner.xcworkspace` (not .xcodeproj)
   - Clean build folder in Xcode
   - Update pods: `cd ios && pod install`

## Next Steps

1. Implement user authentication in your app
2. Add real-time data synchronization
3. Set up push notifications (optional)
4. Configure Firebase Analytics (optional)
5. Set up Firebase Storage for image uploads (optional)

## Demo Mode vs Firebase Mode

The app is currently configured to work in demo mode. To enable Firebase:
1. Update the authentication service to use Firebase Auth
2. Update the data service to sync with Firestore
3. Remove demo user ID and use authenticated user ID

For questions or issues, refer to the [Firebase Flutter documentation](https://firebase.flutter.dev/).
