-- Proper fix for RLS policies (non-recursive)
-- Run this in your Supabase SQL Editor

-- First, disable RLS temporarily
ALTER TABLE users DISABLE ROW LEVEL SECURITY;

-- Drop ALL existing policies
DROP POLICY IF EXISTS "Admin can view all users" ON users;
DROP POLICY IF EXISTS "Admin can update all users" ON users;
DROP POLICY IF EXISTS "Users can insert own profile" ON users;
DROP POLICY IF EXISTS "Admin can delete users" ON users;
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;

-- Re-enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Create simple, non-recursive policies
-- Policy 1: Users can view their own profile
CREATE POLICY "Users can view own profile" ON users
    FOR SELECT
    USING (auth.uid()::text = uid);

-- Policy 2: Users can update their own profile  
CREATE POLICY "Users can update own profile" ON users
    FOR UPDATE
    USING (auth.uid()::text = uid);

-- Policy 3: Users can insert their own profile
CREATE POLICY "Users can insert own profile" ON users
    FOR INSERT
    WITH CHECK (auth.uid()::text = uid);

-- Policy 4: Admin can view all users (check auth.users directly, not users table)
CREATE POLICY "Admin can view all users" ON users
    FOR SELECT
    USING (
        auth.uid()::text = uid
        OR
        -- Check auth.users table directly (no recursion)
        (SELECT email FROM auth.users WHERE id = auth.uid()) = 'admin@gmail.com'
    );

-- Policy 5: Admin can update all users
CREATE POLICY "Admin can update all users" ON users
    FOR UPDATE
    USING (
        auth.uid()::text = uid
        OR
        (SELECT email FROM auth.users WHERE id = auth.uid()) = 'admin@gmail.com'
    );

-- Test the policies
SELECT COUNT(*) as total_users FROM users;
SELECT * FROM users ORDER BY created_at DESC;
