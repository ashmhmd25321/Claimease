import 'package:supabase_flutter/supabase_flutter.dart';
import '../lib/utils/constants.dart';

void main() async {
  print('🔐 Adding Admin User to Supabase...');

  try {
    // Initialize Supabase
    await Supabase.initialize(
      url: SupabaseConstants.url,
      anonKey: SupabaseConstants.anonKey,
    );

    final supabase = Supabase.instance.client;

    // Create admin user
    final response = await supabase.auth.signUp(
      email: 'admin@gmail.com',
      password: '123456',
      data: {
        'display_name': 'Admin User',
        'role': 'admin',
        'is_admin': true,
      },
    );

    if (response.user != null) {
      print('✅ Admin user created successfully!');
      print('📧 Email: admin@gmail.com');
      print('🔑 Password: 123456');
      print('👤 User ID: ${response.user!.id}');

      // Create admin profile in users table
      final userModel = {
        'uid': response.user!.id,
        'email': 'admin@gmail.com',
        'display_name': 'Admin User',
        'role': 'admin',
        'is_admin': true,
        'is_email_verified': true,
        'created_at': DateTime.now().toIso8601String(),
        'last_login_at': DateTime.now().toIso8601String(),
      };

      try {
        await supabase.from('users').insert(userModel);
        print('✅ Admin profile created in users table');
      } catch (e) {
        print('⚠️  Warning: Could not create admin profile: $e');
        print('   You may need to create this manually in Supabase dashboard');
      }
    } else {
      print('❌ Failed to create admin user');
      if (response.user == null) {
        print('   User creation failed');
      }
    }
  } catch (e) {
    print('❌ Error creating admin user: $e');

    if (e.toString().contains('User already registered')) {
      print('ℹ️  Admin user already exists. You can sign in with:');
      print('   Email: admin@gmail.com');
      print('   Password: 123456');
    }
  }

  print('\n📋 Next steps:');
  print('1. Verify the admin user in Supabase Auth dashboard');
  print('2. Check the users table for the admin profile');
  print('3. Test admin login in your app');
  print('4. Set up admin-specific features and screens');
}
