# Fix reCAPTCHA Network Error in Firebase Authentication

## 🚨 **Current Issue**
You're getting reCAPTCHA network errors even though Firebase Authentication is enabled. This is a common issue with Android emulators.

## 🔧 **Solutions (Try in Order)**

### **Solution 1: Enable reCAPTCHA in Firebase Console**
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **claimease-8c1e7**
3. Go to **Authentication** → **Settings** → **Authorized domains**
4. Make sure `localhost` is listed
5. Go to **Authentication** → **Settings** → **Advanced**
6. Enable **reCAPTCHA Enterprise** if available
7. Save changes

### **Solution 2: Use Physical Device (Recommended)**
The Android emulator often has issues with reCAPTCHA. Try on a real Android device:
1. Connect your Android phone via USB
2. Enable USB debugging
3. Run: `flutter run` (it will ask which device to use)
4. Select your physical device

### **Solution 3: Disable reCAPTCHA for Development**
1. Go to Firebase Console → **Authentication** → **Settings**
2. Scroll down to **reCAPTCHA Enterprise**
3. **Disable** it temporarily for testing
4. Save changes
5. Try authentication again

### **Solution 4: Use Test Phone Numbers**
1. Go to Firebase Console → **Authentication** → **Sign-in method**
2. Enable **Phone** authentication
3. Add test phone numbers in **Authentication** → **Settings** → **Phone numbers for testing**
4. Use these numbers for testing (they bypass reCAPTCHA)

### **Solution 5: Web Testing**
Test the authentication on web instead:
1. Run: `flutter run -d chrome`
2. Test authentication in the web browser
3. Web reCAPTCHA usually works better than mobile

## 🧪 **Quick Test**
After applying any solution:
1. Try creating a new account with a different email
2. Try logging in with existing credentials
3. Check Firebase Console → **Authentication** → **Users** for new users

## 🔍 **Verify Firebase Setup**
Make sure these are enabled in Firebase Console:
- ✅ **Authentication** → **Sign-in method** → **Email/Password** is ON
- ✅ **Firestore Database** is created and in test mode
- ✅ **Project ID**: `claimease-8c1e7` matches your app
- ✅ **Package name**: `com.example.claim_ease` matches your app

## 📱 **Alternative: Use Demo Mode**
If you want to test app features immediately:
- Click **"Continue as Guest (Demo Mode)"** on the login screen
- This bypasses Firebase completely and uses local demo data

## 🆘 **Still Not Working?**
1. Wait 5-10 minutes after making Firebase changes
2. Clear app data: Settings → Apps → ClaimEase → Storage → Clear Data
3. Restart the app completely
4. Try a different email address
5. Check Firebase Console for any error logs
