import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/config/app_config.dart';
import 'core/constants/app_constants.dart';
import 'core/services/supabase_service.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_wrapper.dart';
import 'screens/customer_home.dart';
import 'screens/owner_home.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configuration is loaded from AppConfig constants (works on all platforms incl. web).
  // No asset file loading required.

  // Initialize Supabase client.
  await SupabaseService().initialize();

  runApp(const DoughMateApp());
}

class DoughMateApp extends StatelessWidget {
  const DoughMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppConstants.splash,
      routes: {
        AppConstants.splash: (context) => const SplashScreen(),
        AppConstants.authWrapper: (context) => const AuthWrapper(),
        AppConstants.login: (context) => const LoginScreen(),
        AppConstants.register: (context) => const RegisterScreen(),
        AppConstants.customerHome: (context) => const CustomerHomeScreen(),
        AppConstants.ownerHome: (context) => const OwnerHomeScreen(),
      },
    );
  }
}
