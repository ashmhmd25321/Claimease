# Supabase Setup Guide for ClaimEase+

## 🚀 Quick Setup

### 1. Create Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Sign up/Login with your account
3. Click "New Project"
4. Choose your organization
5. Enter project details:
   - **Name**: `ClaimEase`
   - **Database Password**: Choose a strong password
   - **Region**: Choose closest to your users
6. Click "Create new project"

### 2. Get Project Credentials
1. Go to **Settings** → **API**
2. Copy the following values:
   - **Project URL** (looks like: `https://your-project.supabase.co`)
   - **anon public key** (starts with `eyJ...`)

### 3. Update App Configuration
1. Open `lib/utils/constants.dart`
2. Replace the placeholder values:
   ```dart
   class SupabaseConstants {
     static const String url = 'YOUR_SUPABASE_URL'; // Replace with your Project URL
     static const String anonKey = 'YOUR_SUPABASE_ANON_KEY'; // Replace with your anon key
   }
   ```

### 4. Set Up Database Tables
Run these SQL commands in your Supabase SQL Editor:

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
  title TEXT NOT NULL,
  description TEXT,
  category TEXT NOT NULL,
  amount DECIMAL(10,2),
  status TEXT DEFAULT 'pending',
  priority TEXT DEFAULT 'medium',
  incident_date DATE,
  submission_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  photo_urls TEXT[],
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX idx_claims_user_id ON claims(user_id);
CREATE INDEX idx_claims_status ON claims(status);
CREATE INDEX idx_claims_category ON claims(category);

-- Enable Row Level Security (RLS)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE claims ENABLE ROW LEVEL SECURITY;

-- Create RLS policies
-- Users can only see their own data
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

### 5. Set Up Storage Bucket (Optional)
If you want to store claim photos:

1. Go to **Storage** in your Supabase dashboard
2. Click "Create a new bucket"
3. Name: `claim-photos`
4. Make it **Public** if you want photos accessible via URL
5. Set up RLS policies for the bucket

### 6. Configure Authentication
1. Go to **Authentication** → **Settings**
2. Configure **Site URL**: `http://localhost:3000` (for development)
3. Add **Redirect URLs** if needed
4. **Enable email confirmations** if you want email verification

### 7. Test the Setup
1. Run the app: `flutter run`
2. Try creating an account
3. Check your Supabase dashboard to see if the user was created
4. Try creating a claim

## 🔧 Troubleshooting

### Common Issues:

1. **"Invalid API key"**
   - Check that you copied the correct anon key
   - Make sure there are no extra spaces

2. **"Network error"**
   - Check your internet connection
   - Verify the Supabase URL is correct

3. **"User not found"**
   - Make sure RLS policies are set up correctly
   - Check that the user was created in the auth.users table

4. **"Permission denied"**
   - Verify RLS policies allow the operation
   - Check that the user is authenticated

### Getting Help:
- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Discord](https://discord.supabase.com)
- [Flutter Supabase Package](https://pub.dev/packages/supabase_flutter)

## 🎉 You're All Set!

Your ClaimEase app should now be connected to Supabase! Users can:
- ✅ Sign up and sign in
- ✅ Create, read, update, and delete claims
- ✅ Store data securely in the cloud
- ✅ Access their data from any device

Happy coding! 🚀
