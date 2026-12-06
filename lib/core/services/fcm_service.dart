import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:doughmate/core/services/supabase_service.dart';

/// FCM push notification service for DoughMate.
///
/// Handles FCM token registration, refresh, storage in Supabase `device_tokens`,
/// and cleanup on logout. Works on Android and Web.
class FcmService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final SupabaseService _supabase = SupabaseService();

  /// Whether FCM has been initialized.
  bool _isInitialized = false;

  /// Initialize FCM: request permissions, get token, store it, listen to refresh.
  Future<void> init({
    required String profileId,
    required void Function(RemoteMessage)? onMessage,
    required void Function(RemoteMessage)? onMessageOpenedApp,
  }) async {
    if (_isInitialized) return;

    try {
      // Request notification permissions (required on iOS, recommended on Android 13+)
      await _requestPermissions();

      // Register for FCM and listen for the token via onRegistered stream.
      await _messaging.register();

      // Listen to token registration/refresh and re-store.
      _messaging.onRegistered.listen((newToken) async {
        await _saveToken(newToken, profileId);
      });

      // Handle foreground messages (app is open).
      if (onMessage != null) {
        FirebaseMessaging.onMessage.listen(onMessage);
      }

      // Handle notification tap when app is in background/terminated.
      if (onMessageOpenedApp != null) {
        FirebaseMessaging.onMessageOpenedApp.listen(onMessageOpenedApp);
      }

      // Handle background messages (requires top-level handler).
      FirebaseMessaging.onBackgroundMessage(FcmService.backgroundHandler);

      _isInitialized = true;
    } catch (e) {
      // FCM is optional; failure should not block the app.
      if (kDebugMode) {
        print('FCM initialization failed: $e');
      }
    }
  }

  /// Request notification permissions from the OS.
  Future<void> _requestPermissions() async {
    try {
      // iOS/macOS require explicit permission.
      await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      // Android 13+ (API 33+) requires POST_NOTIFICATIONS permission.
      // On Flutter, this is typically handled via the manifest; requestPermission
      // on Android is a no-op for pre-13 but safe to call.
    } catch (e) {
      if (kDebugMode) {
        print('FCM permission request failed: $e');
      }
    }
  }

  /// Upsert the FCM token into the Supabase `device_tokens` table.
  Future<void> _saveToken(String token, String profileId) async {
    try {
      final platform = kIsWeb ? 'web' : 'android';
      await _supabase.client.from('device_tokens').upsert(
        {
          'profile_id': profileId,
          'fcm_token': token,
          'platform': platform,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'profile_id',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Failed to save FCM token to Supabase: $e');
      }
    }
  }

  /// Delete the stored FCM token (call on sign-out).
  Future<void> clearToken({required String profileId}) async {
    try {
      await _supabase.client
          .from('device_tokens')
          .delete()
          .eq('profile_id', profileId);
      await _messaging.unregister();
    } catch (e) {
      if (kDebugMode) {
        print('Failed to clear FCM token: $e');
      }
    }
  }

  /// Get the current FCM token (for debugging or manual re-send).
  Future<String?> getCurrentToken() async {
    // The token is delivered via the onRegistered stream; call register()
    // to trigger a new emission if needed.
    await _messaging.register();
    return null; // Token will arrive via onRegistered listener.
  }

  /// Static background message handler (top-level, isolated).
  ///
  /// Must be a static method so it can be referenced by
  /// `FirebaseMessaging.onBackgroundMessage`. Runs in a separate isolate,
  /// so avoid using Flutter plugins or `setState` here.
  @pragma('vm:entry-point')
  static Future<void> backgroundHandler(RemoteMessage message) async {
    // Background handler runs in a separate isolate.
    // Firebase core must be initialized before accessing Supabase or other plugins.
    try {
      await Firebase.initializeApp();
      // Log or handle minimal background logic here.
      // Full notification handling is done via onMessage / onMessageOpenedApp.
    } catch (_) {
      // Ignore errors in background isolate.
    }
  }
}