import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:doughmate/core/services/supabase_service.dart';
import 'package:doughmate/core/services/fcm_service.dart';
import 'package:doughmate/core/services/notification_service.dart';
import 'package:doughmate/core/models/profiles.dart';

/// Authentication state and actions for DoughMate.
///
/// Manages Firebase Auth session, links users to Supabase profiles,
/// and exposes role-based routing info to the UI.
class AuthProvider extends ChangeNotifier {
  FirebaseAuth? _authInstance;
  final SupabaseService _supabase = SupabaseService();
  final FcmService _fcm = FcmService();
  final NotificationService _notifications = NotificationService();

  /// Firebase Auth instance, lazily initialized. Returns null if Firebase isn't initialized (e.g., tests).
  FirebaseAuth? get _auth {
    if (_authInstance == null) {
      try {
        _authInstance = FirebaseAuth.instance;
      } catch (_) {
        return null;
      }
    }
    return _authInstance;
  }

  User? _firebaseUser;
  Profile? _profile;
  bool _isLoading = false;
  String? _error;
  DoughMateNotification? _lastNotification;

  /// Most recent FCM notification received (for UI display).
  DoughMateNotification? get lastNotification => _lastNotification;

  /// Current Firebase user (null if not signed in).
  User? get user => _firebaseUser;

  /// Current Supabase profile (null if not loaded).
  Profile? get profile => _profile;

  /// Whether the current user is a bakery owner.
  bool get isOwner => _profile?.isOwner ?? false;

  /// Whether the current user is a customer.
  bool get isCustomer => _profile?.isCustomer ?? false;

  /// Whether auth is currently in progress (sign-in/sign-up/etc.).
  bool get isLoading => _isLoading;

  /// Last error message, if any.
  String? get error => _error;

  /// Whether the user is authenticated.
  bool get isAuthenticated => _firebaseUser != null;

  AuthProvider() {
    _firebaseUser = _safeFirebaseUser();
    _listenToAuthChanges();
    // Load profile immediately if there's already a signed-in user
    // (e.g., app reopened with saved session). The auth state listener
    // only fires on changes, not on initial load, so we need to handle
    // the startup case explicitly.
    if (_firebaseUser != null) {
      _loadProfile(_firebaseUser!.uid);
    }
  }

  /// Safely get the current Firebase user without throwing if Firebase isn't initialized.
  User? _safeFirebaseUser() {
    try {
      return _auth?.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Listen to Firebase auth state changes and load profile on sign-in.
  void _listenToAuthChanges() {
    try {
      _auth?.authStateChanges().listen((User? firebaseUser) async {
        _firebaseUser = firebaseUser;

        if (firebaseUser == null) {
          _profile = null;
          _error = null;
          notifyListeners();
          return;
        }

        await _loadProfile(firebaseUser.uid);
      });
    } catch (_) {
      // Firebase not initialized (e.g., in tests); auth state will be null.
    }
  }

  /// Load Supabase profile for the given Firebase UID.
  Future<void> _loadProfile(String firebaseUid) async {
    try {
      final response = await _supabase.client
          .from('profiles')
          .select()
          .eq('firebase_uid', firebaseUid)
          .single();

      _profile = Profile.fromJson(response);
    } catch (e) {
      // Profile may not exist yet (e.g., first sign-in before registration completes).
      _profile = null;
      if (kDebugMode) {
        print('Profile not found for firebase_uid $firebaseUid: $e');
      }
    }

    // Initialize FCM with the user's profile so push tokens are registered.
    if (_profile != null) {
      await _fcm.init(
        profileId: _profile!.id,
        onMessage: _handleForegroundMessage,
        onMessageOpenedApp: _handleMessageOpenedApp,
      );
    }

    notifyListeners();
  }

  /// Set loading state and notify listeners.
  Future<void> _setLoading(bool loading) async {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message and notify listeners.
  void _setError(String? message) {
    _error = message;
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // FCM message handlers
  // -------------------------------------------------------------------------

  /// Handle a notification received while the app is in the foreground.
  void _handleForegroundMessage(RemoteMessage message) {
    _lastNotification = _notifications.parseMessage(message);
    notifyListeners();
  }

  /// Handle a notification tap that opens the app from background/terminated.
  void _handleMessageOpenedApp(RemoteMessage message) {
    _lastNotification = _notifications.parseMessage(message);
    notifyListeners();
  }

  /// Clear the last notification (e.g., after user views it).
  void clearLastNotification() {
    _lastNotification = null;
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Sign up (email/password)
  // -------------------------------------------------------------------------

  /// Register a new user with email/password and create their Supabase profile.
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
    required String role, // 'customer' | 'owner'
    String? bakeryName,
  }) async {
    if (_auth == null) {
      _setError('Firebase not initialized.');
      return false;
    }

    await _setLoading(true);
    _setError(null);

    try {
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update Firebase display name.
      await credential.user?.updateDisplayName(displayName);

      // Create Supabase profile linked to Firebase UID.
      final firebaseUid = credential.user!.uid;
      await _supabase.client.from('profiles').insert({
        'firebase_uid': firebaseUid,
        'email': email,
        'display_name': displayName,
        'role': role,
        'bakery_name': bakeryName,
      });

      await _loadProfile(firebaseUid);
      _setError(null);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthException(e));
      return false;
    } catch (e) {
      _setError('Registration failed: $e');
      return false;
    } finally {
      await _setLoading(false);
    }
  }

  // -------------------------------------------------------------------------
  // Sign in (email/password)
  // -------------------------------------------------------------------------

  /// Sign in with email/password and load the user's profile.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (_auth == null) {
      _setError('Firebase not initialized.');
      return false;
    }

    await _setLoading(true);
    _setError(null);

    try {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _loadProfile(credential.user!.uid);
      _setError(null);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthException(e));
      return false;
    } catch (e) {
      _setError('Sign-in failed: $e');
      return false;
    } finally {
      await _setLoading(false);
    }
  }

  // -------------------------------------------------------------------------
  // Sign out
  // -------------------------------------------------------------------------

  /// Sign out the current user from Firebase and Supabase.
  /// Clears the FCM device token on sign-out.
  Future<void> signOut() async {
    await _setLoading(true);
    _setError(null);

    try {
      // Clear FCM token before signing out.
      if (_firebaseUser != null) {
        await _fcm.clearToken(profileId: _firebaseUser!.uid);
      }
      await _supabase.signOut();
      await _auth?.signOut();
      // authStateChanges listener will clear _profile and _firebaseUser.
      _lastNotification = null;
    } catch (e) {
      _setError('Sign-out failed: $e');
    } finally {
      await _setLoading(false);
    }
  }

  // -------------------------------------------------------------------------
  // Password reset
  // -------------------------------------------------------------------------

  /// Send a password reset email to the given address.
  Future<bool> resetPassword({required String email}) async {
    if (_auth == null) {
      _setError('Firebase not initialized.');
      return false;
    }

    await _setLoading(true);
    _setError(null);

    try {
      await _auth!.sendPasswordResetEmail(email: email);
      _setError(null);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthException(e));
      return false;
    } catch (e) {
      _setError('Password reset failed: $e');
      return false;
    } finally {
      await _setLoading(false);
    }
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  /// Map FirebaseAuthException codes to user-friendly messages.
  String _mapAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'user-not-found':
        return 'No user found for this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }

  /// Clear the current error message.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
