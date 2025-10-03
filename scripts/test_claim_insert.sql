-- Test inserting a claim directly into Supabase
-- Run this in your Supabase SQL Editor

-- First, check if table exists
SELECT EXISTS (
   SELECT FROM information_schema.tables 
   WHERE table_schema = 'public' 
   AND table_name = 'claims'
) as table_exists;

-- If table doesn't exist, create it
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

-- Test insert a sample claim
INSERT INTO claims (
  id,
  user_id,
  policy_number,
  incident_type,
  description,
  status,
  created_at
) VALUES (
  'test-claim-123',
  'test-user-456',
  'POL-123456',
  'accident',
  'Test claim for debugging',
  'submitted',
  NOW()
);

-- Check if the insert worked
SELECT COUNT(*) as total_claims FROM claims;
SELECT * FROM claims ORDER BY created_at DESC LIMIT 5;
