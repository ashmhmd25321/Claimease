# Quick Supabase Setup for ClaimEase+

## 🚀 **Step 1: Create Supabase Project**

1. Go to [supabase.com](https://supabase.com)
2. Click **"Start your project"** or **"Sign up"**
3. Create a new project:
   - **Name**: `ClaimEase`
   - **Database Password**: Choose a strong password (save this!)
   - **Region**: Choose closest to your location
4. Click **"Create new project"**
5. Wait for project setup (takes 1-2 minutes)

## 🔑 **Step 2: Get Your Credentials**

1. In your Supabase dashboard, go to **Settings** → **API**
2. Copy these two values:
   - **Project URL** (looks like: `https://abcdefgh.supabase.co`)
   - **anon public** key (starts with `eyJ...`)

## ⚙️ **Step 3: Update App Configuration**

1. Open `lib/utils/constants.dart`
2. Replace the placeholder values:
   ```dart
   class SupabaseConstants {
     static const String url = 'YOUR_ACTUAL_PROJECT_URL_HERE';
     static const String anonKey = 'YOUR_ACTUAL_ANON_KEY_HERE';
   }
   ```

## 🗄️ **Step 4: Create Database Tables**

In your Supabase dashboard, go to **SQL Editor** and run this:

```sql
-- Create users table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  uid TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE NOT NULL,
  display_name TEXT,
  photo_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_login_at TIMESTAMP WITH TIME ZONE,
  is_email_verified BOOLEAN DEFAULT FALSE
);

-- Create claims table
CREATE TABLE claims (
  id TEXT PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  policy_number TEXT,
  incident_type TEXT NOT NULL,
  description TEXT,
  photo_urls TEXT[],
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_offline BOOLEAN DEFAULT FALSE
);

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE claims ENABLE ROW LEVEL SECURITY;

-- Create policies (users can only access their own data)
CREATE POLICY "Users can view own profile" ON users
  FOR SELECT USING (auth.uid()::text = uid);

CREATE POLICY "Users can update own profile" ON users
  FOR UPDATE USING (auth.uid()::text = uid);

CREATE POLICY "Users can view own claims" ON claims
  FOR SELECT USING (user_id = (SELECT id FROM users WHERE uid = auth.uid()::text));

CREATE POLICY "Users can insert own claims" ON claims
  FOR INSERT WITH CHECK (user_id = (SELECT id FROM users WHERE uid = auth.uid()::text));

CREATE POLICY "Users can update own claims" ON claims
  FOR UPDATE USING (user_id = (SELECT id FROM users WHERE uid = auth.uid()::text));

CREATE POLICY "Users can delete own claims" ON claims
  FOR DELETE USING (user_id = (SELECT id FROM users WHERE uid = auth.uid()::text));
```

## 🎉 **Step 5: Test Your App**

1. Save all files
2. Run `flutter run`
3. Try signing up with a new email
4. Check your Supabase dashboard → **Authentication** → **Users** to see if the user was created

## ✅ **That's It!**

Your app should now work with Supabase! Users can:
- Sign up and sign in
- Create, view, edit, and delete claims
- All data is stored in the cloud

## 🔧 **Need Help?**

- [Supabase Documentation](https://supabase.com/docs)
- [Flutter Supabase Guide](https://supabase.com/docs/guides/getting-started/tutorials/with-flutter)
