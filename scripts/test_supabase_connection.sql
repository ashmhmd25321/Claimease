-- Test Supabase connection and table access
-- Run this in your Supabase SQL Editor

-- Check if we can read from claims table
SELECT COUNT(*) as total_claims FROM claims;

-- Check if we can read from users table
SELECT COUNT(*) as total_users FROM users;

-- Check if we can read from auth.users
SELECT COUNT(*) as total_auth_users FROM auth.users;

-- Check foreign key constraints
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

-- Test a simple insert without foreign key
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
  'test-direct-' || extract(epoch from now())::text,
  'test-user-direct',
  'POL-DIRECT-TEST',
  'Direct SQL test claim',
  'accident',
  500.00,
  'submitted',
  'medium',
  CURRENT_DATE,
  NOW(),
  ARRAY[]::text[],
  'Direct SQL test',
  NOW(),
  NOW()
);

-- Check if the insert worked
SELECT COUNT(*) as total_claims_after FROM claims;
SELECT * FROM claims ORDER BY created_at DESC LIMIT 3;
