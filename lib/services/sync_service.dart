import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/claim_model.dart';
import 'supabase_service.dart';
import 'hive_service.dart';

// Connectivity Provider
final connectivityProvider = StreamProvider<ConnectivityResult>((ref) {
  return Connectivity().onConnectivityChanged;
});

// Sync Status Provider
final syncStatusProvider = StateProvider<String>((ref) => 'idle');

// Offline Claims Provider
final offlineClaimsProvider = Provider<List<ClaimModel>>((ref) {
  return HiveService.getOfflineClaims();
});

class SyncService {
  static Timer? _syncTimer;
  static const Duration _syncInterval = Duration(minutes: 5);

  // Start automatic sync
  static void startAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(_syncInterval, (_) {
      syncOfflineClaims();
    });
  }

  // Stop automatic sync
  static void stopAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  // Check if device is online
  static Future<bool> isOnline() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Sync offline claims to Firebase and Supabase
  static Future<void> syncOfflineClaims() async {
    try {
      // Check if device is online
      if (!await isOnline()) {
        print('Device is offline, skipping sync');
        return;
      }

      // Check if Supabase is available
      if (!await SupabaseService.isNetworkAvailable()) {
        print('Supabase is not available, skipping sync');
        return;
      }

      final offlineClaims = HiveService.getOfflineClaims();

      if (offlineClaims.isEmpty) {
        print('No offline claims to sync');
        return;
      }

      print('Syncing ${offlineClaims.length} offline claims...');

      for (final claim in offlineClaims) {
        try {
          await _syncSingleClaim(claim);
        } catch (e) {
          print('Failed to sync claim ${claim.id}: $e');
          // Continue with other claims
        }
      }

      print('Sync completed');
    } catch (e) {
      print('Sync failed: $e');
    }
  }

  // Sync a single claim
  static Future<void> _syncSingleClaim(ClaimModel claim) async {
    try {
      String? firestoreId;

      // Create claim in Supabase
      if (claim.firestoreId == null) {
        firestoreId = await SupabaseService.createClaim(claim);
      } else {
        firestoreId = claim.firestoreId;
        await SupabaseService.updateClaim(claim);
      }

      // Update local claim with Supabase ID and mark as synced
      final updatedClaim = claim.copyWith(
        firestoreId: firestoreId,
        isOffline: false,
        status: ClaimStatus.synced,
        updatedAt: DateTime.now(),
      );

      await HiveService.updateClaim(updatedClaim);

      print('Successfully synced claim ${claim.id}');
    } catch (e) {
      print('Failed to sync claim ${claim.id}: $e');
      rethrow;
    }
  }

  // Sync specific claim
  static Future<void> syncClaim(ClaimModel claim) async {
    try {
      if (!await isOnline()) {
        throw Exception('Device is offline');
      }

      if (!await SupabaseService.isNetworkAvailable()) {
        throw Exception('Supabase is not available');
      }

      await _syncSingleClaim(claim);
    } catch (e) {
      print('Failed to sync claim ${claim.id}: $e');
      rethrow;
    }
  }

  // Pull claims from Firebase to local storage
  static Future<void> pullClaimsFromFirebase(String userId) async {
    try {
      if (!await isOnline()) {
        throw Exception('Device is offline');
      }

      if (!await SupabaseService.isNetworkAvailable()) {
        throw Exception('Supabase is not available');
      }

      final supabaseClaims = await SupabaseService.getClaims(userId);

      for (final supabaseClaim in supabaseClaims) {
        final localClaim = HiveService.getClaim(supabaseClaim.id);

        if (localClaim == null) {
          // New claim from Supabase, add to local storage
          await HiveService.saveClaim(supabaseClaim);
        } else if (localClaim.updatedAt == null ||
            supabaseClaim.updatedAt != null &&
                supabaseClaim.updatedAt!.isAfter(localClaim.updatedAt!)) {
          // Supabase claim is newer, update local storage
          await HiveService.updateClaim(supabaseClaim);
        }
      }

      print('Successfully pulled claims from Supabase');
    } catch (e) {
      print('Failed to pull claims from Supabase: $e');
      rethrow;
    }
  }

  // Get all claims (local + remote)
  static List<ClaimModel> getAllClaims(String userId) {
    final localClaims = HiveService.getClaimsByUserId(userId);

    // Sort by creation date (newest first)
    localClaims.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return localClaims;
  }

  // Mark claim as offline
  static Future<void> markClaimAsOffline(ClaimModel claim) async {
    final offlineClaim = claim.copyWith(
      isOffline: true,
      status: ClaimStatus.draft,
      updatedAt: DateTime.now(),
    );

    await HiveService.updateClaim(offlineClaim);
  }

  // Delete claim from both local and remote
  static Future<void> deleteClaim(ClaimModel claim) async {
    try {
      // Note: Photo deletion from cloud storage would be handled here
      // For now, we're only using local storage and Supabase

      // Delete from Supabase if it exists there
      if (claim.firestoreId != null) {
        await SupabaseService.deleteClaim(claim.firestoreId!);
      }

      // Delete from local storage
      await HiveService.deleteClaim(claim.id);
    } catch (e) {
      print('Failed to delete claim ${claim.id}: $e');
      rethrow;
    }
  }

  // Force sync all claims
  static Future<void> forceSyncAll(String userId) async {
    try {
      // First pull latest from Firebase
      await pullClaimsFromFirebase(userId);

      // Then push local changes
      await syncOfflineClaims();
    } catch (e) {
      print('Force sync failed: $e');
      rethrow;
    }
  }

  // Get sync statistics
  static Map<String, int> getSyncStats(String userId) {
    final allClaims = HiveService.getClaimsByUserId(userId);
    final offlineClaims = allClaims.where((c) => c.isOffline).length;
    final syncedClaims =
        allClaims.where((c) => c.status == ClaimStatus.synced).length;
    final submittedClaims =
        allClaims.where((c) => c.status == ClaimStatus.submitted).length;

    return {
      'total': allClaims.length,
      'offline': offlineClaims,
      'synced': syncedClaims,
      'submitted': submittedClaims,
    };
  }
}
