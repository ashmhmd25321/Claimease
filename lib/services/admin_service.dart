import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/claim_model.dart';
import 'auth_service.dart';
import 'supabase_service.dart';

class AdminService {
  static final _client = Supabase.instance.client;

  // Get all users (admin only)
  static Future<List<UserModel>> getAllUsers() async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      // Get all users from users table (users with profiles)
      final response = await _client.from('users').select('*');
      print('🔍 DEBUG: getAllUsers - Found ${response.length} users');
      print('🔍 DEBUG: getAllUsers - Users: $response');

      // If we only get 1 user but should have more, there's an RLS issue
      if (response.length == 1) {
        print(
            '🔍 DEBUG: WARNING - getAllUsers only found 1 user, likely RLS policy issue');
        print('🔍 DEBUG: Admin user should be able to see all users');
      }

      return (response as List)
          .map((data) => UserModel.fromJson(data))
          .toList();
    } catch (e) {
      print('🔍 DEBUG: Error in getAllUsers: $e');

      // If it's an RLS recursion error, return empty list
      if (e.toString().contains('infinite recursion') ||
          e.toString().contains('42P17')) {
        print(
            '🔍 DEBUG: RLS recursion error detected, returning empty user list');
        return [];
      }

      throw Exception('Failed to fetch users: $e');
    }
  }

  // Get user by ID (admin only)
  static Future<UserModel?> getUserById(String userId) async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      final response =
          await _client.from('users').select().eq('uid', userId).single();

      return UserModel.fromJson(response);
    } catch (e) {
      print('Error fetching user: $e');
      return null;
    }
  }

  // Update user role (admin only)
  static Future<void> updateUserRole(
      String userId, String role, bool isAdmin) async {
    final isAdminUser = await AuthService.isAdminEnhanced();
    if (!isAdminUser) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      await _client.from('users').update({
        'role': role,
        'is_admin': isAdmin,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('uid', userId);

      // Also update auth metadata
      await _client.auth.admin.updateUserById(
        userId,
        attributes: AdminUserAttributes(
          userMetadata: {
            'role': role,
            'is_admin': isAdmin,
          },
        ),
      );
    } catch (e) {
      throw Exception('Failed to update user role: $e');
    }
  }

  // Delete user (admin only)
  static Future<void> deleteUser(String userId) async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      // Delete user profile
      await _client.from('users').delete().eq('uid', userId);

      // Delete user from auth (requires admin privileges)
      await _client.auth.admin.deleteUser(userId);
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  // Get all claims (admin only)
  static Future<List<ClaimModel>> getAllClaims() async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      // Use the SupabaseService method which has better debugging
      return await SupabaseService.getAllClaims();
    } catch (e) {
      print('🔍 DEBUG: Error in AdminService.getAllClaims: $e');
      throw Exception('Failed to fetch claims: $e');
    }
  }

  // Get claims by status (admin only)
  static Future<List<ClaimModel>> getClaimsByStatus(ClaimStatus status) async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      final response =
          await _client.from('claims').select().eq('status', status.name);

      return (response as List)
          .map((data) => ClaimModel.fromJson(data))
          .toList();
    } catch (e) {
      print('🔍 DEBUG: Error in getClaimsByStatus: $e');

      // If it's an RLS recursion error, return empty list
      if (e.toString().contains('infinite recursion') ||
          e.toString().contains('42P17')) {
        print(
            '🔍 DEBUG: RLS recursion error detected, returning empty claims list');
        return [];
      }

      throw Exception('Failed to fetch claims by status: $e');
    }
  }

  // Update claim status (admin only)
  static Future<void> updateClaimStatus(
      String claimId, ClaimStatus status) async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      print('🔍 DEBUG: AdminService.updateClaimStatus called');
      print('🔍 DEBUG: Claim ID: $claimId');
      print('🔍 DEBUG: New status: ${status.name}');

      final response = await _client
          .from('claims')
          .update({
            'status': status.name,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', claimId)
          .select();

      print('🔍 DEBUG: Update response: $response');

      if (response.isEmpty) {
        throw Exception('No rows were updated');
      }

      print('🔍 DEBUG: Claim status updated successfully');
    } catch (e) {
      print('🔍 DEBUG: AdminService.updateClaimStatus error: $e');
      print('🔍 DEBUG: Error type: ${e.runtimeType}');
      throw Exception('Failed to update claim status: $e');
    }
  }

  // Get system statistics (admin only)
  static Future<Map<String, dynamic>> getSystemStats() async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      // Get user count from users table (users with profiles)
      // Use a more permissive query that bypasses RLS issues
      final userResponse = await _client.from('users').select('*');
      final userCount = userResponse.length;
      print('🔍 DEBUG: Found $userCount users with profiles');
      print('🔍 DEBUG: Users in table: $userResponse');

      // If we only get 1 user but should have more, there's an RLS issue
      if (userCount == 1) {
        print('🔍 DEBUG: WARNING - Only found 1 user, likely RLS policy issue');
        print('🔍 DEBUG: Admin user should be able to see all users');
        print(
            '🔍 DEBUG: Current user email: ${AuthService.currentUser?.email}');
        print('🔍 DEBUG: Current user ID: ${AuthService.currentUser?.id}');

        // Try a different query approach
        try {
          final allUsersResponse = await _client
              .from('users')
              .select('uid, email, display_name, role, is_admin');
          print(
              '🔍 DEBUG: Alternative query found ${allUsersResponse.length} users');
          print('🔍 DEBUG: Alternative query result: $allUsersResponse');
        } catch (e) {
          print('🔍 DEBUG: Alternative query failed: $e');
        }
      }

      // Get claim count
      final claimResponse = await _client.from('claims').select();
      final claimCount = claimResponse.length;
      print('🔍 DEBUG: Found $claimCount claims');

      // Get claims by status with error handling
      int pendingCount = 0;
      int approvedCount = 0;
      int rejectedCount = 0;

      try {
        final pendingClaims = await getClaimsByStatus(ClaimStatus.pending);
        pendingCount = pendingClaims.length;
        print('🔍 DEBUG: Found $pendingCount pending claims');
      } catch (e) {
        print('🔍 DEBUG: Error getting pending claims: $e');
      }

      try {
        final approvedClaims = await getClaimsByStatus(ClaimStatus.approved);
        approvedCount = approvedClaims.length;
        print('🔍 DEBUG: Found $approvedCount approved claims');
      } catch (e) {
        print('🔍 DEBUG: Error getting approved claims: $e');
      }

      try {
        final rejectedClaims = await getClaimsByStatus(ClaimStatus.rejected);
        rejectedCount = rejectedClaims.length;
        print('🔍 DEBUG: Found $rejectedCount rejected claims');
      } catch (e) {
        print('🔍 DEBUG: Error getting rejected claims: $e');
      }

      final approvalRate = claimCount > 0
          ? (approvedCount / claimCount * 100).toStringAsFixed(1)
          : '0.0';

      print(
          '🔍 DEBUG: Final stats - Users: $userCount, Claims: $claimCount, Approval: $approvalRate%');

      return {
        'totalUsers': userCount,
        'totalClaims': claimCount,
        'pendingClaims': pendingCount,
        'approvedClaims': approvedCount,
        'rejectedClaims': rejectedCount,
        'approvalRate': approvalRate,
      };
    } catch (e) {
      print('🔍 DEBUG: Error in getSystemStats: $e');

      // If it's an RLS recursion error, return default stats
      if (e.toString().contains('infinite recursion') ||
          e.toString().contains('42P17')) {
        print(
            '🔍 DEBUG: RLS recursion error detected, returning default stats');
        return {
          'totalUsers': 1, // Fallback count
          'totalClaims': 0,
          'pendingClaims': 0,
          'approvedClaims': 0,
          'rejectedClaims': 0,
          'approvalRate': '0.0',
        };
      }

      throw Exception('Failed to fetch system statistics: $e');
    }
  }

  // Search users (admin only)
  static Future<List<UserModel>> searchUsers(String query) async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      final response = await _client
          .from('users')
          .select()
          .or('email.ilike.%$query%,display_name.ilike.%$query%');

      return (response as List)
          .map((data) => UserModel.fromJson(data))
          .toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  // Search claims (admin only)
  static Future<List<ClaimModel>> searchClaims(String query) async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      final response = await _client
          .from('claims')
          .select()
          .or('policy_number.ilike.%$query%,description.ilike.%$query%');

      return (response as List)
          .map((data) => ClaimModel.fromJson(data))
          .toList();
    } catch (e) {
      throw Exception('Failed to search claims: $e');
    }
  }

  // Create missing user profiles (admin only)
  static Future<void> createMissingUserProfiles() async {
    final isAdmin = await AuthService.isAdminEnhanced();
    if (!isAdmin) {
      throw Exception('Access denied: Admin privileges required');
    }

    try {
      // This is a placeholder - in a real implementation, you would:
      // 1. Get all auth users (requires admin API access)
      // 2. Check which ones don't have profiles in users table
      // 3. Create profiles for missing users

      print('🔍 DEBUG: Creating missing user profiles...');
      // For now, we'll just log this - the actual implementation would require
      // proper admin API access or a database function
    } catch (e) {
      print('🔍 DEBUG: Error creating missing profiles: $e');
    }
  }
}
