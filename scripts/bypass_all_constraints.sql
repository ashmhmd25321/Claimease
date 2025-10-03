-- Bypass all constraints and test direct insert
-- Run this in your Supabase SQL Editor

-- Step 1: Temporarily disable RLS on claims table
ALTER TABLE claims DISABLE ROW LEVEL SECURITY;

-- Step 2: Drop foreign key constraint temporarily
ALTER TABLE claims DROP CONSTRAINT IF EXISTS claims_user_id_fkey;

-- Step 3: Test direct insert with any user ID
INSERT INTO claims (
  id,
  user_id,
  title,
  description,
  category,
  amount,
  status,
  priority,
  incident_date,
  submission_date,
  photo_urls,
  notes,
  created_at,
  updated_at
) VALUES (
  'bypass-test-' || extract(epoch from now())::text,
  'any-user-id-123', -- This doesn't need to exist in users table
  'BYPASS TEST',
  'Testing without any constraints',
  'accident',
  100.00,
  'submitted',
  'high',
  CURRENT_DATE,
  NOW(),
  ARRAY['test1.jpg', 'test2.jpg'],
  'Bypass test notes',
  NOW(),
  NOW()
);

-- Step 4: Check if it worked
SELECT COUNT(*) as total_claims FROM claims;
SELECT * FROM claims WHERE title = 'BYPASS TEST' ORDER BY created_at DESC;

-- Step 5: Re-enable constraints (optional)
-- ALTER TABLE claims ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE claims ADD CONSTRAINT claims_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
