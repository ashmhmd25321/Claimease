-- Test manual claim insert to see if the table works
-- Run this in your Supabase SQL Editor

-- First, let's see what users exist
SELECT id, email FROM auth.users LIMIT 5;

-- Get a real user ID to test with
SELECT id FROM auth.users WHERE email = 'admin@gmail.com' LIMIT 1;

-- Test insert with a real user ID (replace with actual UUID from above query)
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
  'test-claim-' || extract(epoch from now())::text,
  (SELECT id FROM auth.users WHERE email = 'admin@gmail.com' LIMIT 1),
  'POL-123456',
  'Test claim for debugging',
  'accident',
  1000.00,
  'submitted',
  'medium',
  CURRENT_DATE,
  NOW(),
  ARRAY['photo1.jpg', 'photo2.jpg'],
  'Test notes',
  NOW(),
  NOW()
);

-- Check if the insert worked
SELECT COUNT(*) as total_claims FROM claims;
SELECT * FROM claims ORDER BY created_at DESC LIMIT 5;
