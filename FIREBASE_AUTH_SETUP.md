# Firebase Authentication Setup - Quick Fix

## 🚨 **Current Issue**
You're getting "Network error" because Firebase Authentication is not enabled in your Firebase Console.

## ✅ **Quick Fix (5 minutes)**

### Step 1: Enable Firebase Authentication
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click on your project: **claimease-8c1e7**
3. In the left sidebar, click **Authentication**
4. Click **Get started** (if first time)
5. Click **Sign-in method** tab
6. Click **Email/Password**
7. **Enable** the first option: "Email/Password"
8. Click **Save**

### Step 2: Configure Authorized Domains
1. In the **Sign-in method** page, scroll down
2. Under **Authorized domains**, you should see:
   - `localhost` (already there)
   - Add any other domains you need
3. Click **Save**

### Step 3: Enable Firestore Database
1. In the left sidebar, click **Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (for development)
4. Select a location (choose closest to you)
5. Click **Done**

## 🧪 **Test After Setup**
1. Try logging in with: `test1@gmail.com` / `your-password`
2. Try creating a new account
3. Check Firebase Console → Authentication → Users (you should see users)

## 🔍 **Verify Setup**
After enabling Authentication, you should see:
- ✅ Users appear in Firebase Console → Authentication → Users
- ✅ User profiles appear in Firestore Database → users collection
- ✅ No more "Network error" messages

## 📱 **Alternative: Continue as Guest**
If you want to test the app features without Firebase:
- Use the "Continue as Guest (Demo Mode)" button on the login screen
- This will let you explore the app with demo data

## 🆘 **Still Having Issues?**
If you still get network errors after setup:
1. Wait 2-3 minutes for Firebase changes to propagate
2. Try restarting the app
3. Check that your internet connection is stable
4. Verify you're using the correct Firebase project
