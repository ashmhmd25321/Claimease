-- Check all users in your database
-- Run this in your Supabase SQL Editor

-- Check users in auth.users (all registered users)
SELECT 
  'auth.users' as table_name,
  COUNT(*) as user_count
FROM auth.users;

-- Check users in users table (users with profiles)
SELECT 
  'users' as table_name,
  COUNT(*) as user_count
FROM users;

-- Show all auth users
SELECT 
  id,
  email,
  created_at,
  email_confirmed_at,
  raw_user_meta_data
FROM auth.users
ORDER BY created_at DESC;

-- Show all users with profiles
SELECT 
  uid,
  email,
  display_name,
  role,
  is_admin,
  created_at
FROM users
ORDER BY created_at DESC;

-- Check if admin user exists in both tables
SELECT 
  'Admin in auth.users' as check_type,
  COUNT(*) as count
FROM auth.users 
WHERE email = 'admin@gmail.com';

SELECT 
  'Admin in users table' as check_type,
  COUNT(*) as count
FROM users 
WHERE email = 'admin@gmail.com';
