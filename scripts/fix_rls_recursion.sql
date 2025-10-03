-- Fix infinite recursion in RLS policies
-- Run this in your Supabase SQL Editor

-- First, drop ALL existing policies on users table
DROP POLICY IF EXISTS "Admin can view all users" ON users;
DROP POLICY IF EXISTS "Admin can update all users" ON users;
DROP POLICY IF EXISTS "Users can insert own profile" ON users;
DROP POLICY IF EXISTS "Admin can delete users" ON users;
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;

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

-- Policy 4: Admin can view all users (based on email, not recursive check)
CREATE POLICY "Admin can view all users" ON users
    FOR SELECT
    USING (
        auth.uid()::text = uid
        OR
        -- Check if the current user's email is admin@gmail.com
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE id = auth.uid() 
            AND email = 'admin@gmail.com'
        )
    );

-- Policy 5: Admin can update all users
CREATE POLICY "Admin can update all users" ON users
    FOR UPDATE
    USING (
        auth.uid()::text = uid
        OR
        EXISTS (
            SELECT 1 FROM auth.users 
            WHERE id = auth.uid() 
            AND email = 'admin@gmail.com'
        )
    );

-- Test the policies
SELECT COUNT(*) as total_users FROM users;
SELECT * FROM users ORDER BY created_at DESC;
