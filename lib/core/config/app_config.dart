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
  static const String firebaseApiKey = 'your-firebase-api-key';
  static const String firebaseAuthDomain = 'your-project.firebaseapp.com';
  static const String firebaseProjectId = 'your-project-id';
  static const String firebaseStorageBucket = 'your-project.appspot.com';
  static const String firebaseMessagingSenderId = 'your-sender-id';
  static const String firebaseAppId = 'your-app-id';
  static const String firebaseMeasurementId = 'your-measurement-id';

  // ---------------------------------------------------------------
  // Supabase configuration
  // Replace these placeholder values with your actual Supabase project
  // credentials from the Supabase Dashboard (Project Settings > API).
  // ---------------------------------------------------------------
  static const String supabaseUrl = 'https://your-project-ref.supabase.co';
  static const String supabaseAnonKey = 'your-supabase-anon-key';
  static const String supabaseServiceRoleKey =
      'your-supabase-service-role-key';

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
