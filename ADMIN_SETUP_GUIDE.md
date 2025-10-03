# Admin User Setup Guide

## Overview
This guide explains how to set up an admin user for your ClaimEase+ application.

## Admin User Details
- **Email**: admin@gmail.com
- **Password**: 123456
- **Role**: admin
- **Permissions**: Full system access

## Setup Instructions

### Method 1: Using Supabase Dashboard (Recommended)

1. **Go to Supabase Dashboard**
   - Navigate to your Supabase project
   - Go to Authentication > Users

2. **Add New User**
   - Click "Add User" or "Invite User"
   - Email: `admin@gmail.com`
   - Password: `123456`
   - Auto Confirm User: ✅ Yes
   - Click "Create User"

3. **Update User Metadata**
   - Click on the created user
   - Go to "Raw User Meta Data"
   - Add the following JSON:
   ```json
   {
     "display_name": "Admin User",
     "role": "admin",
     "is_admin": true
   }
   ```

4. **Create User Profile**
   - Go to SQL Editor in Supabase
   - Run the following SQL:
   ```sql
   INSERT INTO users (
     uid,
     email,
     display_name,
     role,
     is_admin,
     is_email_verified,
     created_at,
     last_login_at
   ) VALUES (
     (SELECT id FROM auth.users WHERE email = 'admin@gmail.com' LIMIT 1),
     'admin@gmail.com',
     'Admin User',
     'admin',
     true,
     true,
     NOW(),
     NOW()
   ) ON CONFLICT (uid) DO UPDATE SET
     role = 'admin',
     is_admin = true,
     updated_at = NOW();
   ```

### Method 2: Using SQL Script

1. **Run the SQL Script**
   - Open `scripts/add_admin_user.sql` in your Supabase SQL Editor
   - Execute the script

2. **Verify Setup**
   - Check that the user appears in Authentication > Users
   - Verify the user profile exists in the users table

## Admin Features

### Admin Dashboard
- **Access**: Available at `/admin` route
- **Features**:
  - System statistics overview
  - User management
  - Claims management
  - Search functionality

### Admin Permissions
- **User Management**: View, edit, delete users
- **Claims Management**: View all claims, update status
- **System Statistics**: Access to system-wide metrics
- **Search**: Search users and claims

### Admin Service Methods
- `getAllUsers()` - Get all users
- `getUserById()` - Get specific user
- `updateUserRole()` - Change user role
- `deleteUser()` - Remove user
- `getAllClaims()` - Get all claims
- `updateClaimStatus()` - Update claim status
- `getSystemStats()` - Get system statistics

## Testing Admin Access

1. **Login as Admin**
   - Use email: `admin@gmail.com`
   - Use password: `123456`

2. **Verify Admin Features**
   - Check that "Admin Actions" section appears on home screen
   - Navigate to Admin Dashboard
   - Test admin-specific functionality

3. **Check Role Verification**
   - Admin users will see additional UI elements
   - Non-admin users cannot access admin routes

## Security Notes

- **Change Default Password**: Consider changing the default password after setup
- **Role Verification**: All admin functions verify admin status before execution
- **Access Control**: Admin routes are protected and require admin authentication

## Troubleshooting

### Common Issues

1. **Admin User Not Created**
   - Check Supabase authentication settings
   - Verify email confirmation is disabled
   - Check user metadata is properly set

2. **Admin Features Not Showing**
   - Verify `AuthService.isAdmin` returns true
   - Check user metadata contains `role: 'admin'`
   - Ensure user profile exists in users table

3. **Permission Denied Errors**
   - Check RLS policies allow admin access
   - Verify user has admin role in database
   - Check Supabase service role permissions

### Verification Queries

```sql
-- Check admin user exists
SELECT * FROM auth.users WHERE email = 'admin@gmail.com';

-- Check user profile
SELECT * FROM users WHERE email = 'admin@gmail.com';

-- Check user metadata
SELECT raw_user_meta_data FROM auth.users WHERE email = 'admin@gmail.com';
```

## Next Steps

1. **Test Admin Login**: Verify you can log in as admin
2. **Test Admin Dashboard**: Check all admin features work
3. **Create Additional Admins**: Add more admin users if needed
4. **Set Up Monitoring**: Monitor admin activities
5. **Security Review**: Review and update security policies

## Support

If you encounter issues:
1. Check Supabase logs for authentication errors
2. Verify database permissions and RLS policies
3. Test with a regular user account first
4. Check Flutter app logs for role verification errors
