import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/claim_model.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;
  static const String bucketName = 'claim-photos';
  static const _uuid = Uuid();

  // Upload single photo
  static Future<String> uploadPhoto(File imageFile) async {
    try {
      // Generate unique filename
      final fileName = '${_uuid.v4()}${path.extension(imageFile.path)}';
      final filePath = 'claims/$fileName';

      // Upload file to Supabase Storage
      await _client.storage.from(bucketName).upload(filePath, imageFile);

      // Get public URL
      final publicUrl = _client.storage.from(bucketName).getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload photo: $e');
    }
  }

  // Upload multiple photos
  static Future<List<String>> uploadPhotos(List<File> imageFiles) async {
    try {
      final List<String> urls = [];

      for (final file in imageFiles) {
        final url = await uploadPhoto(file);
        urls.add(url);
      }

      return urls;
    } catch (e) {
      throw Exception('Failed to upload photos: $e');
    }
  }

  // Delete photo
  static Future<void> deletePhoto(String url) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      // Find the bucket index and get the file path
      final bucketIndex = pathSegments.indexOf(bucketName);
      if (bucketIndex != -1 && bucketIndex + 1 < pathSegments.length) {
        final filePath = pathSegments.sublist(bucketIndex + 1).join('/');

        await _client.storage.from(bucketName).remove([filePath]);
      }
    } catch (e) {
      throw Exception('Failed to delete photo: $e');
    }
  }

  // Delete multiple photos
  static Future<void> deletePhotos(List<String> urls) async {
    try {
      for (final url in urls) {
        await deletePhoto(url);
      }
    } catch (e) {
      throw Exception('Failed to delete photos: $e');
    }
  }

  // Get signed URL for private access (if needed)
  static Future<String> getSignedUrl(String filePath,
      {int expiresIn = 3600}) async {
    try {
      final signedUrl = await _client.storage
          .from(bucketName)
          .createSignedUrl(filePath, expiresIn);

      return signedUrl;
    } catch (e) {
      throw Exception('Failed to get signed URL: $e');
    }
  }

  // Check if bucket exists and create if not
  static Future<void> ensureBucketExists() async {
    try {
      final buckets = await _client.storage.listBuckets();
      final bucketExists = buckets.any((bucket) => bucket.name == bucketName);

      if (!bucketExists) {
        await _client.storage.createBucket(
          bucketName,
          const BucketOptions(
            public: true, // Make bucket public for easy access
          ),
        );
      }
    } catch (e) {
      throw Exception('Failed to ensure bucket exists: $e');
    }
  }

  // Get file info
  static Future<FileObject> getFileInfo(String filePath) async {
    try {
      final files = await _client.storage
          .from(bucketName)
          .list(path: path.dirname(filePath));

      final fileName = path.basename(filePath);
      return files.firstWhere((file) => file.name == fileName);
    } catch (e) {
      throw Exception('Failed to get file info: $e');
    }
  }

  // List files in a folder
  static Future<List<FileObject>> listFiles(String folderPath) async {
    try {
      return await _client.storage.from(bucketName).list(path: folderPath);
    } catch (e) {
      throw Exception('Failed to list files: $e');
    }
  }

  // Check if file exists
  static Future<bool> fileExists(String filePath) async {
    try {
      await _client.storage.from(bucketName).download(filePath);
      return true;
    } catch (e) {
      return false;
    }
  }

  // User Profile Methods

  // Create user profile
  static Future<void> createUserProfile(UserModel userModel) async {
    try {
      await _client.from('users').insert(userModel.toJson());
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  // Get user profile
  static Future<UserModel?> getUserProfile(String uid) async {
    try {
      final response =
          await _client.from('users').select().eq('uid', uid).maybeSingle();

      if (response != null) {
        return UserModel.fromJson(response);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Update user profile
  static Future<void> updateUserProfile(UserModel userModel) async {
    try {
      await _client
          .from('users')
          .update(userModel.toJson())
          .eq('uid', userModel.uid);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Delete user profile
  static Future<void> deleteUserProfile(String uid) async {
    try {
      await _client.from('users').delete().eq('uid', uid);
    } catch (e) {
      throw Exception('Failed to delete user profile: $e');
    }
  }

  // Claim Management Methods

  // Test Supabase connection
  static Future<bool> testConnection() async {
    try {
      print('🔍 DEBUG: Testing Supabase connection...');
      final response = await _client.from('claims').select('count').limit(1);
      print('🔍 DEBUG: Connection test successful: $response');
      return true;
    } catch (e) {
      print('🔍 DEBUG: Connection test failed: $e');
      return false;
    }
  }

  // Create claim
  static Future<String> createClaim(ClaimModel claim) async {
    try {
      print('🔍 DEBUG: SupabaseService.createClaim called');
      print('🔍 DEBUG: Supabase client initialized: ${_client != null}');
      print('🔍 DEBUG: Current auth user: ${_client.auth.currentUser?.email}');
      print('🔍 DEBUG: Current auth user ID: ${_client.auth.currentUser?.id}');
      print('🔍 DEBUG: Claim JSON: ${claim.toJson()}');
      print('🔍 DEBUG: User ID: ${claim.userId}');
      print('🔍 DEBUG: User ID type: ${claim.userId.runtimeType}');

      // Test connection first
      final connectionOk = await testConnection();
      if (!connectionOk) {
        throw Exception('Supabase connection test failed');
      }

      final claimData = claim.toJson();
      print('🔍 DEBUG: Final claim data: $claimData');

      print('🔍 DEBUG: About to call Supabase insert...');
      final response = await _client.from('claims').insert(claimData).select();

      print('🔍 DEBUG: Supabase response: $response');
      print('🔍 DEBUG: Response type: ${response.runtimeType}');
      print('🔍 DEBUG: Response length: ${response.length}');

      if (response.isEmpty) {
        throw Exception('Empty response from Supabase');
      }

      return response.first['id'] as String;
    } catch (e) {
      print('🔍 DEBUG: SupabaseService.createClaim error: $e');
      print('🔍 DEBUG: Error type: ${e.runtimeType}');
      print('🔍 DEBUG: Full error: ${e.toString()}');
      print('🔍 DEBUG: Stack trace: ${StackTrace.current}');
      throw Exception('Failed to create claim: $e');
    }
  }

  // Get claims for user
  static Future<List<ClaimModel>> getClaims(String userId) async {
    try {
      print('🔍 DEBUG: SupabaseService.getClaims called');
      print('🔍 DEBUG: User ID: $userId');
      print('🔍 DEBUG: User ID type: ${userId.runtimeType}');

      final response = await _client
          .from('claims')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      print('🔍 DEBUG: Raw response: $response');
      print('🔍 DEBUG: Response length: ${response.length}');

      if (response.isEmpty) {
        print('🔍 DEBUG: No claims found for user');
        return [];
      }

      final claims = response.map<ClaimModel>((data) {
        print('🔍 DEBUG: Processing claim data: $data');
        return ClaimModel.fromJson(data);
      }).toList();

      print('🔍 DEBUG: Successfully parsed ${claims.length} claims');
      return claims;
    } catch (e) {
      print('🔍 DEBUG: SupabaseService.getClaims error: $e');
      print('🔍 DEBUG: Error type: ${e.runtimeType}');
      throw Exception('Failed to get claims: $e');
    }
  }

  // Update claim
  static Future<void> updateClaim(ClaimModel claim) async {
    try {
      print('🔍 DEBUG: SupabaseService.updateClaim called');
      print('🔍 DEBUG: Claim ID: ${claim.id}');
      print('🔍 DEBUG: Claim data: ${claim.toJson()}');

      final response = await _client
          .from('claims')
          .update(claim.toJson())
          .eq('id', claim.id)
          .select();

      print('🔍 DEBUG: Update response: $response');

      if (response.isEmpty) {
        throw Exception('No rows were updated');
      }
    } catch (e) {
      print('🔍 DEBUG: SupabaseService.updateClaim error: $e');
      print('🔍 DEBUG: Error type: ${e.runtimeType}');
      throw Exception('Failed to update claim: $e');
    }
  }

  // Delete claim
  static Future<void> deleteClaim(String claimId) async {
    try {
      print('🔍 DEBUG: SupabaseService.deleteClaim called');
      print('🔍 DEBUG: Claim ID: $claimId');

      final response =
          await _client.from('claims').delete().eq('id', claimId).select();

      print('🔍 DEBUG: Delete response: $response');

      if (response.isEmpty) {
        throw Exception('No rows were deleted');
      }
    } catch (e) {
      print('🔍 DEBUG: SupabaseService.deleteClaim error: $e');
      print('🔍 DEBUG: Error type: ${e.runtimeType}');
      throw Exception('Failed to delete claim: $e');
    }
  }

  // Get all claims (for admin)
  static Future<List<ClaimModel>> getAllClaims() async {
    try {
      print('🔍 DEBUG: SupabaseService.getAllClaims called');

      final response = await _client
          .from('claims')
          .select()
          .order('created_at', ascending: false);

      print('🔍 DEBUG: Raw response: $response');
      print('🔍 DEBUG: Response length: ${response.length}');

      if (response.isEmpty) {
        print('🔍 DEBUG: No claims found');
        return [];
      }

      final claims = response.map<ClaimModel>((data) {
        print('🔍 DEBUG: Processing claim data: $data');
        return ClaimModel.fromJson(data);
      }).toList();

      print('🔍 DEBUG: Successfully parsed ${claims.length} claims');
      return claims;
    } catch (e) {
      print('🔍 DEBUG: SupabaseService.getAllClaims error: $e');
      print('🔍 DEBUG: Error type: ${e.runtimeType}');
      throw Exception('Failed to get all claims: $e');
    }
  }

  // Check network availability (simple connectivity check)
  static Future<bool> isNetworkAvailable() async {
    try {
      // Try to make a simple request to Supabase
      await _client.from('users').select().limit(1);
      return true;
    } catch (e) {
      return false;
    }
  }
}
