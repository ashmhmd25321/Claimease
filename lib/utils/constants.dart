class AppConstants {
  // App Information
  static const String appName = 'ClaimEase+';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String hiveBoxName = 'claim_ease_box';
  static const String settingsBoxName = 'settings_box';

  // Supabase Configuration
  static const String supabaseBucketName = 'claim-photos';
}

class SupabaseConstants {
  // Go to https://supabase.com and create a new project
  // Then copy the Project URL and anon key from Settings > API
  static const String url = 'https://etgxkhhplrsygxdmtlwv.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImV0Z3hraGhwbHJzeWd4ZG10bHd2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTk0ODM1MjEsImV4cCI6MjA3NTA1OTUyMX0.EGYletmQuE59BSIcrhPByBHY-fkHMjFB_s0fK4AQLlY';

  // Image Configuration
  static const int maxImageSize = 5; // MB
  static const int maxImagesPerClaim = 5;
  static const int imageCompressionQuality = 80;
  static const int imageMaxWidth = 1920;
  static const int imageMaxHeight = 1080;

  // Sync Configuration
  static const int syncIntervalMinutes = 5;
  static const int maxRetryAttempts = 3;

  // Validation Rules
  static const int minPasswordLength = 6;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 1000;

  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 2.0;

  // Animation Durations
  static const int shortAnimationDuration = 200;
  static const int mediumAnimationDuration = 300;
  static const int longAnimationDuration = 500;

  // Error Messages
  static const String networkErrorMessage =
      'Please check your internet connection and try again.';
  static const String genericErrorMessage =
      'Something went wrong. Please try again.';
  static const String authErrorMessage =
      'Authentication failed. Please try again.';
  static const String syncErrorMessage =
      'Failed to sync data. Your changes are saved locally.';

  // Success Messages
  static const String claimCreatedMessage = 'Claim created successfully!';
  static const String claimUpdatedMessage = 'Claim updated successfully!';
  static const String claimDeletedMessage = 'Claim deleted successfully!';
  static const String syncSuccessMessage = 'Data synced successfully!';

  // Feature Flags
  static const bool enableOfflineMode = true;
  static const bool enablePhotoCompression = true;
  static const bool enableAutoSync = true;
  static const bool enableGoogleSignIn = true;

  // API Endpoints (if needed for future expansion)
  static const String baseApiUrl = 'https://api.claimease.com';
  static const String claimsEndpoint = '/api/claims';
  static const String usersEndpoint = '/api/users';

  // Privacy and Terms URLs
  static const String privacyPolicyUrl = 'https://claimease.com/privacy';
  static const String termsOfServiceUrl = 'https://claimease.com/terms';

  // Support Information
  static const String supportEmail = 'support@claimease.com';
  static const String supportPhone = '+1-800-CLAIMEASE';

  // Development Configuration
  static const bool isDebugMode = true;
  static const bool enableLogging = true;
  static const bool enableCrashReporting = true;
}
