import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/app_config.dart';

/// Singleton service for Supabase client initialization and access.
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;

  SupabaseClient? _client;

  SupabaseService._internal();

  /// Initialize Supabase with credentials from AppConfig.
  /// Call this once in main() before runApp().
  Future<void> initialize() async {
    if (_client != null) return;

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );

    _client = Supabase.instance.client;
  }

  /// Returns the initialized Supabase client.
  /// Throws if [initialize] hasn't been called yet.
  SupabaseClient get client {
    if (_client == null) {
      throw StateError(
        'SupabaseService not initialized. Call SupabaseService().initialize() '
        'before accessing the client.',
      );
    }
    return _client!;
  }

  /// Returns the current authenticated session user, or null if not signed in.
  User? get currentUser => _client?.auth.currentUser;

  /// Returns the current auth session, or null if not signed in.
  Session? get currentSession => _client?.auth.currentSession;

  /// Stream of auth state changes.
  Stream<AuthState> get authStateChanges => _client!.auth.onAuthStateChange;

  /// Sign out the current user.
  Future<void> signOut() async {
    await _client!.auth.signOut();
  }
}
