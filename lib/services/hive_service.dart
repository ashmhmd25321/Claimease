import 'package:hive_flutter/hive_flutter.dart';
import '../models/claim_model.dart';

class HiveService {
  static const String claimsBoxName = 'claims_box';
  static const String settingsBoxName = 'settings_box';

  static Box<ClaimModel>? _claimsBox;
  static Box<dynamic>? _settingsBox;

  static Future<void> initialize() async {
    // Register adapters
    Hive.registerAdapter(ClaimModelAdapter());
    Hive.registerAdapter(ClaimStatusAdapter());
    Hive.registerAdapter(IncidentTypeAdapter());

    // Open boxes
    _claimsBox = await Hive.openBox<ClaimModel>(claimsBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
  }

  // Claims Box Operations
  static Box<ClaimModel> get claimsBox {
    if (_claimsBox == null) {
      throw Exception('HiveService not initialized. Call initialize() first.');
    }
    return _claimsBox!;
  }

  static Box<dynamic> get settingsBox {
    if (_settingsBox == null) {
      throw Exception('HiveService not initialized. Call initialize() first.');
    }
    return _settingsBox!;
  }

  // Claim Operations
  static Future<void> saveClaim(ClaimModel claim) async {
    await claimsBox.put(claim.id, claim);
  }

  static ClaimModel? getClaim(String claimId) {
    return claimsBox.get(claimId);
  }

  static List<ClaimModel> getAllClaims() {
    return claimsBox.values.toList();
  }

  static List<ClaimModel> getOfflineClaims() {
    return claimsBox.values.where((claim) => claim.isOffline).toList();
  }

  static List<ClaimModel> getClaimsByUserId(String userId) {
    return claimsBox.values.where((claim) => claim.userId == userId).toList();
  }

  static Future<void> deleteClaim(String claimId) async {
    await claimsBox.delete(claimId);
  }

  static Future<void> updateClaim(ClaimModel claim) async {
    await claimsBox.put(claim.id, claim);
  }

  // Settings Operations
  static Future<void> setBool(String key, bool value) async {
    await settingsBox.put(key, value);
  }

  static bool getBool(String key, {bool defaultValue = false}) {
    return settingsBox.get(key, defaultValue: defaultValue) as bool;
  }

  static Future<void> setString(String key, String value) async {
    await settingsBox.put(key, value);
  }

  static String getString(String key, {String defaultValue = ''}) {
    return settingsBox.get(key, defaultValue: defaultValue) as String;
  }

  static Future<void> setInt(String key, int value) async {
    await settingsBox.put(key, value);
  }

  static int getInt(String key, {int defaultValue = 0}) {
    return settingsBox.get(key, defaultValue: defaultValue) as int;
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await claimsBox.clear();
    await settingsBox.clear();
  }

  // Close boxes
  static Future<void> close() async {
    await _claimsBox?.close();
    await _settingsBox?.close();
  }
}

