-- COMPLETE FIX: Disable RLS completely to see all users
-- Run this in your Supabase SQL Editor

-- Step 1: Check current RLS status
SELECT schemaname, tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'users';

-- Step 2: Drop ALL policies
DROP POLICY IF EXISTS "Admin can view all users" ON users;
DROP POLICY IF EXISTS "Admin can update all users" ON users;
DROP POLICY IF EXISTS "Users can insert own profile" ON users;
DROP POLICY IF EXISTS "Admin can delete users" ON users;
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;

-- Step 3: Disable RLS completely
ALTER TABLE users DISABLE ROW LEVEL SECURITY;

-- Step 4: Verify we can see all users
SELECT COUNT(*) as total_users FROM users;
SELECT uid, email, display_name, role, is_admin FROM users ORDER BY created_at DESC;

-- Step 5: Test with current user context
SELECT 
  auth.uid() as current_user_id,
  (SELECT email FROM auth.users WHERE id = auth.uid()) as current_user_email;
