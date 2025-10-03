-- Add Admin User to Supabase
-- Run this script in your Supabase SQL Editor

-- First, create the admin user in auth.users (this needs to be done through Supabase Auth)
-- You can do this manually in the Supabase Dashboard > Authentication > Users > Add User
-- Email: admin@gmail.com
-- Password: 123456
-- Auto Confirm User: Yes

-- Then run this SQL to create the admin profile in the users table
INSERT INTO users (
  uid,
  email,
  display_name,
  role,
  is_admin,
  is_email_verified,
  created_at,
  last_login_at
) VALUES (
  (SELECT id FROM auth.users WHERE email = 'admin@gmail.com' LIMIT 1),
  'admin@gmail.com',
  'Admin User',
  'admin',
  true,
  true,
  NOW(),
  NOW()
) ON CONFLICT (uid) DO UPDATE SET
  role = 'admin',
  is_admin = true,
  updated_at = NOW();

-- Verify the admin user was created
SELECT 
  uid,
  email,
  display_name,
  role,
  is_admin,
  created_at
FROM users 
WHERE email = 'admin@gmail.com';
