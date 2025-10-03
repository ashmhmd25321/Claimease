-- Create missing user profiles for auth users
-- Run this in your Supabase SQL Editor

-- Check which auth users don't have profiles
SELECT 
    au.id,
    au.email,
    au.created_at,
    CASE WHEN u.uid IS NULL THEN 'Missing Profile' ELSE 'Has Profile' END as profile_status
FROM auth.users au
LEFT JOIN users u ON au.id::text = u.uid
ORDER BY au.created_at DESC;

-- Create profiles for auth users who don't have them
INSERT INTO users (uid, email, display_name, created_at, last_login_at, is_email_verified, role, is_admin)
SELECT 
    au.id::text as uid,
    au.email,
    COALESCE(au.raw_user_meta_data->>'display_name', au.email) as display_name,
    au.created_at,
    au.last_sign_in_at as last_login_at,
    au.email_confirmed_at IS NOT NULL as is_email_verified,
    CASE 
        WHEN au.email = 'admin@gmail.com' THEN 'admin'
        ELSE 'user'
    END as role,
    CASE 
        WHEN au.email = 'admin@gmail.com' THEN true
        ELSE false
    END as is_admin
FROM auth.users au
LEFT JOIN users u ON au.id::text = u.uid
WHERE u.uid IS NULL;

-- Check the result
SELECT COUNT(*) as total_users FROM users;
SELECT uid, email, role, is_admin FROM users ORDER BY created_at DESC;
