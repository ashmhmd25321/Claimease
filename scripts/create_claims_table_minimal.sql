-- Create claims table in Supabase (MINIMAL version - no RLS)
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

-- Test the table
SELECT COUNT(*) as total_claims FROM claims;
SELECT * FROM claims ORDER BY created_at DESC LIMIT 5;
