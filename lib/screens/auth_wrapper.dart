import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doughmate/core/providers/auth_provider.dart';
import 'login_screen.dart';
import 'customer_home.dart';
import 'owner_home.dart';

/// Wraps authentication state and routes users to the appropriate shell.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _authResolved = false;
  Timer? _authTimeoutTimer;

  @override
  void initState() {
    super.initState();
    // Timeout: if auth state doesn't resolve within 5 seconds, show login screen anyway
    _authTimeoutTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _authResolved = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _authTimeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        // While auth state is still resolving, show splash.
        // This covers both Firebase auth initialization and profile loading.
        if (!_authResolved && (auth.isLoading || auth.profile == null && auth.isAuthenticated)) {
          return const SplashScreenPlaceholder();
        }

        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        // Role-based routing: owner → Owner shell, customer → Customer shell.
        if (auth.isOwner) {
          return const OwnerHomeScreen();
        }

        return const CustomerHomeScreen();
      },
    );
  }
}

/// Lightweight splash placeholder while auth state resolves.
class SplashScreenPlaceholder extends StatelessWidget {
  const SplashScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF8B4513), // crustBrown
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(Colors.white),
        ),
      ),
    );
  }
}