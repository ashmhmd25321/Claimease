-- Fix foreign key constraint issue in claims table
-- Run this in your Supabase SQL Editor

-- Check current foreign key constraints
SELECT 
    tc.constraint_name, 
    tc.table_name, 
    kcu.column_name, 
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM 
    information_schema.table_constraints AS tc 
    JOIN information_schema.key_column_usage AS kcu
      ON tc.constraint_name = kcu.constraint_name
      AND tc.table_schema = kcu.table_schema
    JOIN information_schema.constraint_column_usage AS ccu
      ON ccu.constraint_name = tc.constraint_name
      AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY' 
AND tc.table_name='claims';

-- Drop the foreign key constraint
ALTER TABLE claims DROP CONSTRAINT IF EXISTS claims_user_id_fkey;

-- Test insert with the admin user ID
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
  '22fe8680-349e-4290-a867-56004ba06bc6',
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
