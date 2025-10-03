-- Temporarily disable RLS to fix admin dashboard
-- Run this in your Supabase SQL Editor

-- Drop ALL existing policies on users table
DROP POLICY IF EXISTS "Admin can view all users" ON users;
DROP POLICY IF EXISTS "Admin can update all users" ON users;
DROP POLICY IF EXISTS "Users can insert own profile" ON users;
DROP POLICY IF EXISTS "Admin can delete users" ON users;
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;

-- Temporarily disable RLS on users table
ALTER TABLE users DISABLE ROW LEVEL SECURITY;

-- Test that we can now see all users
SELECT COUNT(*) as total_users FROM users;
SELECT * FROM users ORDER BY created_at DESC;

-- Note: This is a temporary fix. In production, you should:
-- 1. Create proper non-recursive RLS policies
-- 2. Re-enable RLS with: ALTER TABLE users ENABLE ROW LEVEL SECURITY;
