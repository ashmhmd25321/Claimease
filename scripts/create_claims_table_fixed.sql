-- Create claims table in Supabase (Fixed version with proper type casting)
-- Run this in your Supabase SQL Editor

-- Create claims table
CREATE TABLE IF NOT EXISTS claims (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  policy_number TEXT NOT NULL,
  incident_type TEXT NOT NULL,
  description TEXT NOT NULL,
  photo_urls TEXT[] DEFAULT '{}',
  status TEXT NOT NULL DEFAULT 'submitted',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE,
  is_offline BOOLEAN DEFAULT FALSE,
  firestore_id TEXT
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_claims_user_id ON claims(user_id);
CREATE INDEX IF NOT EXISTS idx_claims_status ON claims(status);
CREATE INDEX IF NOT EXISTS idx_claims_created_at ON claims(created_at);

-- Enable RLS (Row Level Security)
ALTER TABLE claims ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own claims" ON claims;
DROP POLICY IF EXISTS "Users can insert own claims" ON claims;
DROP POLICY IF EXISTS "Users can update own claims" ON claims;
DROP POLICY IF EXISTS "Users can delete own claims" ON claims;
DROP POLICY IF EXISTS "Admin can view all claims" ON claims;
DROP POLICY IF EXISTS "Admin can update all claims" ON claims;
DROP POLICY IF EXISTS "Admin can delete all claims" ON claims;

-- Create RLS policies with proper type casting
-- Policy 1: Users can view their own claims
CREATE POLICY "Users can view own claims" ON claims
    FOR SELECT
    USING (auth.uid()::text = user_id);

-- Policy 2: Users can insert their own claims
CREATE POLICY "Users can insert own claims" ON claims
    FOR INSERT
    WITH CHECK (auth.uid()::text = user_id);

-- Policy 3: Users can update their own claims
CREATE POLICY "Users can update own claims" ON claims
    FOR UPDATE
    USING (auth.uid()::text = user_id);

-- Policy 4: Users can delete their own claims
CREATE POLICY "Users can delete own claims" ON claims
    FOR DELETE
    USING (auth.uid()::text = user_id);

-- Policy 5: Admin can view all claims
CREATE POLICY "Admin can view all claims" ON claims
    FOR SELECT
    USING (
        auth.uid()::text = user_id
        OR
        EXISTS (
            SELECT 1 FROM users 
            WHERE uid = auth.uid()::text 
            AND (role = 'admin' OR is_admin = true)
        )
    );

-- Policy 6: Admin can update all claims
CREATE POLICY "Admin can update all claims" ON claims
    FOR UPDATE
    USING (
        auth.uid()::text = user_id
        OR
        EXISTS (
            SELECT 1 FROM users 
            WHERE uid = auth.uid()::text 
            AND (role = 'admin' OR is_admin = true)
        )
    );

-- Policy 7: Admin can delete all claims
CREATE POLICY "Admin can delete all claims" ON claims
    FOR DELETE
    USING (
        EXISTS (
            SELECT 1 FROM users 
            WHERE uid = auth.uid()::text 
            AND (role = 'admin' OR is_admin = true)
        )
    );

-- Test the table
SELECT COUNT(*) as total_claims FROM claims;
SELECT * FROM claims ORDER BY created_at DESC LIMIT 5;
