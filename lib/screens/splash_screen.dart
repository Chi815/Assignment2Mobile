import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_logo.dart';
import '../core/constants/app_constants.dart';

/// Splash screen shown on app launch.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToAuth();
  }

  Future<void> _navigateToAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppConstants.authWrapper);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.crustBrown,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLogo(size: 80, withText: true),
            const SizedBox(height: 24),
            const Text(
              'Fresh bakery, effortless pre-ordering.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.buttercream,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.buttercream),
            ),
          ],
        ),
      ),
    );
  }
}
