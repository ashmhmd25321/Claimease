-- Debug app submission by testing the exact data format
-- Run this in your Supabase SQL Editor

-- First, let's see what the app is trying to insert
-- This simulates what ClaimModel.toJson() produces

-- Get the current user ID from auth.users (replace with actual user ID)
SELECT id, email FROM auth.users ORDER BY created_at DESC LIMIT 3;

-- Test insert with the exact format the app uses
-- Replace 'YOUR_USER_ID_HERE' with an actual user ID from above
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
  'claim-' || extract(epoch from now())::text,
  'YOUR_USER_ID_HERE', -- Replace with actual user ID
  'POL-123456',
  'Test claim from app simulation',
  'accident',
  0.0,
  'submitted',
  'medium',
  CURRENT_DATE,
  NOW(),
  ARRAY[]::text[],
  '',
  NOW(),
  NOW()
);

-- Check if it worked
SELECT COUNT(*) as total_claims FROM claims;
SELECT * FROM claims ORDER BY created_at DESC LIMIT 3;
