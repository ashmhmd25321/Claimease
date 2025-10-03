-- Fix RLS policies to allow admin users to see all users
-- Run this in your Supabase SQL Editor

-- First, let's see what RLS policies exist
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename = 'users';

-- Drop existing restrictive policies
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;
DROP POLICY IF EXISTS "Users can insert own profile" ON users;

-- Create new policies that allow admin users to see all users
CREATE POLICY "Admin can view all users" ON users
    FOR SELECT
    USING (
        -- Allow if user is viewing their own profile
        auth.uid()::text = uid
        OR
        -- Allow if user is admin (check both metadata and users table)
        EXISTS (
            SELECT 1 FROM users 
            WHERE uid = auth.uid()::text 
            AND (role = 'admin' OR is_admin = true)
        )
        OR
        -- Allow if user metadata shows admin
        (auth.jwt() ->> 'user_metadata')::jsonb ->> 'role' = 'admin'
        OR
        (auth.jwt() ->> 'user_metadata')::jsonb ->> 'is_admin' = 'true'
    );

CREATE POLICY "Admin can update all users" ON users
    FOR UPDATE
    USING (
        -- Allow if user is updating their own profile
        auth.uid()::text = uid
        OR
        -- Allow if user is admin
        EXISTS (
            SELECT 1 FROM users 
            WHERE uid = auth.uid()::text 
            AND (role = 'admin' OR is_admin = true)
        )
        OR
        -- Allow if user metadata shows admin
        (auth.jwt() ->> 'user_metadata')::jsonb ->> 'role' = 'admin'
        OR
        (auth.jwt() ->> 'user_metadata')::jsonb ->> 'is_admin' = 'true'
    );

CREATE POLICY "Users can insert own profile" ON users
    FOR INSERT
    WITH CHECK (auth.uid()::text = uid);

CREATE POLICY "Admin can delete users" ON users
    FOR DELETE
    USING (
        -- Allow if user is admin
        EXISTS (
            SELECT 1 FROM users 
            WHERE uid = auth.uid()::text 
            AND (role = 'admin' OR is_admin = true)
        )
        OR
        -- Allow if user metadata shows admin
        (auth.jwt() ->> 'user_metadata')::jsonb ->> 'role' = 'admin'
        OR
        (auth.jwt() ->> 'user_metadata')::jsonb ->> 'is_admin' = 'true'
    );

-- Test the policies
SELECT COUNT(*) as total_users FROM users;
SELECT * FROM users ORDER BY created_at DESC;
