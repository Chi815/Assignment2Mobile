import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doughmate/core/providers/auth_provider.dart';
import 'login_screen.dart';
import 'customer_home.dart';
import 'owner_home.dart';

/// Wraps authentication state and routes users to the appropriate shell.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        // While auth state is still resolving, show splash.
        if (auth.isLoading) {
          return const SplashScreenPlaceholder();
        }

        if (!auth.isAuthenticated) {
          return LoginScreen();
        }

        // Role-based routing: owner → Owner shell, customer → Customer shell.
        if (auth.isOwner) {
          return OwnerHomeScreen();
        }

        return CustomerHomeScreen();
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


