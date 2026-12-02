/// DoughMate application configuration.
///
/// Centralized configuration for Firebase, Supabase, and app settings.
/// Values are defined as constants so they work on all platforms
/// (Android, iOS, Windows, Web) without requiring asset file loading.
class AppConfig {
  // ---------------------------------------------------------------
  // Firebase configuration
  // Replace these placeholder values with your actual Firebase project config
  // from the Firebase Console (Project Settings > General > Your apps).
  // ---------------------------------------------------------------
  static const String firebaseApiKey = 'AIzaSyBeTEjiYAy7TVH-Pt7mrKmsDqXzsjSbuHk';
  static const String firebaseAuthDomain = 'doughmate-a5428.firebaseapp.com';
  static const String firebaseProjectId = 'doughmate-a5428';
  static const String firebaseStorageBucket = 'doughmate-a5428.firebasestorage.app';
  static const String firebaseMessagingSenderId = '1052008828933';
  static const String firebaseAppId = '1:1052008828933:android:e7f792079c09ca822c8c6c';
  static const String firebaseMeasurementId = '';

  // ---------------------------------------------------------------
  // Supabase configuration
  // Replace these placeholder values with your actual Supabase project
  // credentials from the Supabase Dashboard (Project Settings > API).
  // ---------------------------------------------------------------
  static const String supabaseUrl = 'https://zrhucdscecvqjrclshzc.supabase.co/rest/v1/';
  static const String supabaseAnonKey = 'sb_publishable_uzZ94Dg2YPmp4yqzm3fIXg_B4z4N_Xq';
  static const String supabaseServiceRoleKey =
      '';

  // ---------------------------------------------------------------
  // App configuration
  // ---------------------------------------------------------------
  static const String appName = 'DoughMate';
  static const String appEnv = 'development';

  // Firebase options for firebase_core initialization.
  static const Map<String, String> firebaseOptions = {
    'apiKey': firebaseApiKey,
    'authDomain': firebaseAuthDomain,
    'projectId': firebaseProjectId,
    'storageBucket': firebaseStorageBucket,
    'messagingSenderId': firebaseMessagingSenderId,
    'appId': firebaseAppId,
    'measurementId': firebaseMeasurementId,
  };
}
