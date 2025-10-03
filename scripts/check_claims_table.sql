-- Check if claims table exists and its structure
-- Run this in your Supabase SQL Editor

-- Check if claims table exists
SELECT EXISTS (
   SELECT FROM information_schema.tables 
   WHERE table_schema = 'public' 
   AND table_name = 'claims'
) as table_exists;

-- If table exists, show its structure
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'claims'
ORDER BY ordinal_position;

-- Check if there are any claims in the table
SELECT COUNT(*) as total_claims FROM claims;

-- Show recent claims if any exist
SELECT * FROM claims ORDER BY created_at DESC LIMIT 5;
