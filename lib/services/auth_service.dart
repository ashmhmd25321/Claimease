import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import 'supabase_service.dart';

// Auth State Provider
final authStateProvider = StreamProvider<User?>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange
      .map((data) => data.session?.user);
});

// Current User Provider
final currentUserProvider = Provider<User?>((ref) {
  return Supabase.instance.client.auth.currentUser;
});

// User Profile Provider
final userProfileProvider = FutureProvider<UserModel?>((ref) async {
  final user = ref.watch(authStateProvider).when(
        data: (user) => user,
        loading: () => null,
        error: (_, __) => null,
      );

  if (user != null) {
    return await SupabaseService.getUserProfile(user.id);
  }
  return null;
});

class AuthService {
  static final SupabaseClient _client = Supabase.instance.client;

  // Get current user
  static User? get currentUser => _client.auth.currentUser;

  // Check if user has an active session
  static bool get isLoggedIn => _client.auth.currentSession != null;

  // Get current session
  static Session? get currentSession => _client.auth.currentSession;

  // Sign in with email and password
  static Future<AuthResponse> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // Update last login time
      if (response.user != null) {
        await _updateLastLogin(response.user!);
      }

      return response;
    } on AuthException catch (e) {
      // Handle specific Supabase auth errors
      if (e.message.contains('Invalid login credentials')) {
        throw Exception('Invalid email or password. Please try again.');
      } else if (e.message.contains('Email not confirmed')) {
        // This shouldn't happen with email confirmation disabled
        throw Exception(
            'Account verification required. Please contact support.');
      } else if (e.message.contains('Too many requests')) {
        throw Exception('Too many login attempts. Please try again later.');
      }
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      // Handle any other errors
      throw Exception('Authentication failed: $e');
    }
  }

  // Sign up with email and password
  static Future<AuthResponse> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: displayName != null ? {'display_name': displayName} : null,
      );

      // Wait for the auth state to be properly established
      if (response.user != null) {
        // Wait a bit for the auth context to be established
        await Future.delayed(const Duration(milliseconds: 500));

        // Check if user is authenticated before creating profile
        if (_client.auth.currentUser != null) {
          final userModel = UserModel(
            uid: response.user!.id,
            email: response.user!.email!,
            displayName:
                displayName ?? response.user!.userMetadata?['display_name'],
            photoURL: response.user!.userMetadata?['avatar_url'],
            createdAt: DateTime.now(),
            lastLoginAt: DateTime.now(),
            isEmailVerified:
                true, // Since email confirmation is disabled, consider all users verified
          );
          await SupabaseService.createUserProfile(userModel);
        }
      }

      return response;
    } on AuthException catch (e) {
      // Handle specific Supabase auth errors
      if (e.message.contains('User already registered')) {
        throw Exception('An account already exists with this email address.');
      } else if (e.message.contains('Password should be at least')) {
        throw Exception(
            'Password is too weak. Please choose a stronger password.');
      } else if (e.message.contains('Invalid email')) {
        throw Exception('Invalid email address format.');
      } else if (e.message.contains('Email not confirmed')) {
        // This shouldn't happen with email confirmation disabled, but handle it just in case
        throw Exception('Please check your email and confirm your account.');
      }
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      // Handle any other errors
      throw Exception('Authentication failed: $e');
    }
  }

  // Sign in with Google (temporarily disabled due to plugin compatibility)
  static Future<AuthResponse> signInWithGoogle() async {
    throw Exception(
        'Google Sign-In is temporarily disabled. Please use email/password authentication.');
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  // Send password reset email
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw Exception('Failed to send reset email: ${e.message}');
    }
  }

  // Update password
  static Future<void> updatePassword(String newPassword) async {
    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        await _client.auth.updateUser(UserAttributes(password: newPassword));
      } else {
        throw Exception('No user is currently signed in');
      }
    } on AuthException catch (e) {
      throw Exception('Failed to update password: ${e.message}');
    }
  }

  // Send email verification
  static Future<void> sendEmailVerification() async {
    try {
      final user = _client.auth.currentUser;
      if (user != null && user.emailConfirmedAt == null) {
        await _client.auth.resend(type: OtpType.signup, email: user.email!);
      } else {
        throw Exception(
            'No user is currently signed in or email is already verified');
      }
    } on AuthException catch (e) {
      throw Exception('Failed to send verification email: ${e.message}');
    }
  }

  // Delete user account
  static Future<void> deleteAccount() async {
    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        await _client.auth.admin.deleteUser(user.id);
      } else {
        throw Exception('No user is currently signed in');
      }
    } on AuthException catch (e) {
      throw Exception('Failed to delete account: ${e.message}');
    }
  }

  // Helper method to update last login time
  static Future<void> _updateLastLogin(User user) async {
    try {
      final userProfile = await SupabaseService.getUserProfile(user.id);
      if (userProfile != null) {
        final updatedProfile =
            userProfile.copyWith(lastLoginAt: DateTime.now());
        await SupabaseService.updateUserProfile(updatedProfile);
      }
    } catch (e) {
      // Don't throw error for this, it's not critical
      print('Failed to update last login time: $e');
    }
  }

  // Admin role checking
  static bool get isAdmin {
    final user = _client.auth.currentUser;
    if (user == null) {
      print('🔍 DEBUG: No current user');
      return false;
    }

    // Check user metadata for admin role
    final role = user.userMetadata?['role'] as String?;
    final isAdmin = user.userMetadata?['is_admin'] as bool?;

    print('🔍 DEBUG: User metadata - role: $role, is_admin: $isAdmin');
    print('🔍 DEBUG: Full user metadata: ${user.userMetadata}');

    return role == 'admin' || isAdmin == true;
  }

  // Enhanced admin checking that also checks users table
  static Future<bool> isAdminEnhanced() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      print('🔍 DEBUG: No current user in isAdminEnhanced');
      return false;
    }

    print('🔍 DEBUG: Current user email: ${user.email}');
    print('🔍 DEBUG: Current user ID: ${user.id}');

    // First check metadata
    final role = user.userMetadata?['role'] as String?;
    final isAdmin = user.userMetadata?['is_admin'] as bool?;

    print('🔍 DEBUG: Metadata check - role: $role, isAdmin: $isAdmin');

    if (role == 'admin' || isAdmin == true) {
      print('🔍 DEBUG: Admin status confirmed from metadata');
      return true;
    }

    // If metadata doesn't have admin info, check users table
    try {
      print('🔍 DEBUG: Checking users table for admin status...');
      final profile = await SupabaseService.getUserProfile(user.id);
      print('🔍 DEBUG: Profile from users table: ${profile?.toJson()}');

      final isAdminFromProfile =
          profile?.isAdmin == true || profile?.role == 'admin';
      print('🔍 DEBUG: Admin status from profile: $isAdminFromProfile');

      return isAdminFromProfile;
    } catch (e) {
      print('🔍 DEBUG: Error checking admin status from profile: $e');
      // If we can't check the profile, fall back to email check
      if (user.email == 'admin@gmail.com') {
        print('🔍 DEBUG: Fallback admin check - email is admin@gmail.com');
        return true;
      }
      return false;
    }
  }

  // Simple admin check based on email (fallback method)
  static bool get isAdminByEmail {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    final isAdminEmail = user.email == 'admin@gmail.com';
    print(
        '🔍 DEBUG: isAdminByEmail - email: ${user.email}, isAdmin: $isAdminEmail');
    return isAdminEmail;
  }

  // Debug method to check admin status from users table
  static Future<bool> isAdminFromProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      final profile = await SupabaseService.getUserProfile(user.id);
      print(
          '🔍 DEBUG: Profile from users table - role: ${profile?.role}, isAdmin: ${profile?.isAdmin}');
      return profile?.isAdmin == true || profile?.role == 'admin';
    } catch (e) {
      print('🔍 DEBUG: Error getting profile: $e');
      return false;
    }
  }

  static String get userRole {
    final user = _client.auth.currentUser;
    if (user == null) return 'user';

    return user.userMetadata?['role'] as String? ?? 'user';
  }

  // Get current user with role information
  static Future<UserModel?> getCurrentUserWithRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    try {
      final profile = await SupabaseService.getUserProfile(user.id);
      return profile;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }
}
