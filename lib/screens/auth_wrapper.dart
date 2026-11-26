import 'package:flutter/material.dart';
import 'login_screen.dart';

/// Wraps authentication state and routes users to the appropriate shell.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO Phase 3: Connect to Firebase Auth state listener.
    // For now, show the login screen as the entry point.
    return const LoginScreen();
  }
}
