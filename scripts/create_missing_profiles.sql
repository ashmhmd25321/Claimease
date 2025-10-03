-- Create profiles for all auth users who don't have profiles in the users table
-- Run this in your Supabase SQL Editor

-- First, let's see what auth users exist
SELECT 
  id,
  email,
  created_at,
  raw_user_meta_data
FROM auth.users
ORDER BY created_at DESC;

-- Now create profiles for users who don't have them
INSERT INTO users (uid, email, display_name, created_at, last_login_at, is_email_verified, role, is_admin)
SELECT 
  au.id::text as uid,
  au.email,
  COALESCE(au.raw_user_meta_data->>'display_name', au.email) as display_name,
  au.created_at,
  au.last_sign_in_at as last_login_at,
  au.email_confirmed_at IS NOT NULL as is_email_verified,
  COALESCE(au.raw_user_meta_data->>'role', 'user') as role,
  COALESCE((au.raw_user_meta_data->>'is_admin')::boolean, false) as is_admin
FROM auth.users au
LEFT JOIN users u ON au.id::text = u.uid
WHERE u.uid IS NULL;

-- Check the result
SELECT COUNT(*) as total_users FROM users;
SELECT * FROM users ORDER BY created_at DESC;
